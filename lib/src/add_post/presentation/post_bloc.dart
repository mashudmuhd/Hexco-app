import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hexco_app/common/failure.dart';
import 'package:hexco_app/src/add_post/data/models/post_model.dart';
import 'package:hexco_app/src/add_post/domain/entities/add_post_entity.dart';

import '../domain/use_case/create_post_usecase.dart';
import '../domain/use_case/get_approved_post_usecase.dart';
import '../domain/use_case/toggle_like_usecase.dart';
import '../domain/use_case/upload_post_usecase.dart';
import '../domain/use_case/delete_post_usecase.dart';
import '../domain/use_case/update_post_usecase.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

part 'post_event.dart';
part 'post_state.dart';

class PostBloc extends HydratedBloc<PostEvent, PostState> {
  final GetApprovedPostsUseCase getPosts;
  final UploadMediaUseCase uploadMedia;
  final CreatePostUseCase createPost;
  final ToggleLikeUseCase toggleLike;
  final DeletePostUseCase deletePost;
  final UpdatePostUseCase updatePost;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  PostBloc({
    required this.getPosts,
    required this.uploadMedia,
    required this.createPost,
    required this.toggleLike,
    required this.deletePost,
    required this.updatePost,
  }) : super(const PostInitial()) {
    on<LoadPostsEvent>(_onLoadPosts);
    on<CreatePostEvent>(_onCreatePost);
    on<ToggleLikeEvent>(_onToggleLike);
    on<DeletePostEvent>(_onDeletePost);
    on<UpdatePostEvent>(_onUpdatePost);
    on<ResetPostEvent>((event, emit) => emit(const PostInitial()));
  }

  @override
  PostState? fromJson(Map<String, dynamic> json) {
    try {
      final posts = (json['posts'] as List)
          .map((e) => PostEntity.fromMap(e as Map<String, dynamic>))
          .toList();
      return PostState(posts: posts);
    } catch (_) {
      return null;
    }
  }

  @override
  Map<String, dynamic>? toJson(PostState state) {
    return {'posts': state.posts.map((e) => e.toMap()).toList()};
  }

  Future<void> _onLoadPosts(
    LoadPostsEvent event,
    Emitter<PostState> emit,
  ) async {
    if (state.posts.isEmpty) {
      emit(state.copyWith(isLoading: true));
    }

    try {
      final stream = await getPosts.call(params: const NoParams());

      await emit.forEach<Either<Failure, List<PostEntity>>>(
        stream,
        onData: (either) {
          return either.fold(
            (failure) {
              if (_auth.currentUser == null) return const PostInitial();
              return state.copyWith(error: failure.message, isLoading: false);
            },
            (posts) => state.copyWith(
              posts: posts,
              isLoading: false,
              error: null,
            ),
          );
        },
        onError: (e, _) {
          if (_auth.currentUser == null) return const PostInitial();
          return state.copyWith(error: e.toString(), isLoading: false);
        },
      );
    } catch (e) {
      if (_auth.currentUser != null) {
        emit(state.copyWith(error: e.toString(), isLoading: false));
      }
    }
  }

  Future<void> _onCreatePost(
    CreatePostEvent event,
    Emitter<PostState> emit,
  ) async {
    // Reset postCreated flag and show loading
    emit(state.copyWith(isLoading: true, postCreated: false));

    try {
      String? mediaUrl;
      String? thumbnailUrl;
      final userId = _auth.currentUser!.uid;

      if (event.filePath != null) {
        final uploadResult = await uploadMedia.call(
          params: UploadMediaParams(
            filePath: event.filePath!,
            userId: event.userId,
            isVideo: event.isVideo,
          ),
        );

        bool uploadFailed = false;
        uploadResult.fold(
          (failure) {
            emit(state.copyWith(error: failure.message, isLoading: false));
            uploadFailed = true;
          },
          (url) => mediaUrl = url,
        );

        if (uploadFailed) return;

        if (event.isVideo && mediaUrl != null) {
          thumbnailUrl = mediaUrl!.replaceAll('.mp4', '.jpg');
        }
      }

      final newPost = PostModel(
        id: FirebaseFirestore.instance.collection('posts').doc().id,
        userId: userId,
        userName: _auth.currentUser!.displayName ?? 'Anonymous',
        text: event.text,
        mediaUrl: mediaUrl,
        mediaType: event.isVideo ? 'video' : 'image',
        thumbnailUrl: thumbnailUrl,
        timestamp: DateTime.now(),
        isApproved: false,
        likes: [],
        comments: 0,
      );

      final result = await createPost.call(params: newPost);
      result.fold(
        (failure) =>
            emit(state.copyWith(error: failure.message, isLoading: false)),
        (_) {
          emit(state.copyWith(isLoading: false, postCreated: true));
          // Reset postCreated immediately so it doesn't trigger again
          emit(state.copyWith(postCreated: false));
        },
      );
    } catch (e) {
      emit(
          state.copyWith(error: 'Failed to create post: $e', isLoading: false));
    }
  }

  Future<void> _onToggleLike(
    ToggleLikeEvent event,
    Emitter<PostState> emit,
  ) async {
    final userId = _auth.currentUser!.uid;

    if (state.posts.isEmpty) return;

    // Optimistic update
    final updatedPosts = state.posts.map((post) {
      if (post.id == event.postId) {
        final isLiked = post.likes.contains(userId);
        return post.copyWith(
          likes: isLiked
              ? post.likes.where((id) => id != userId).toList()
              : [...post.likes, userId],
        );
      }
      return post;
    }).toList();

    emit(state.copyWith(posts: updatedPosts));

    // Make the API call
    final result = await toggleLike.call(
      params: ToggleLikeParams(postId: event.postId, userId: userId),
    );

    result.fold(
      (failure) {
        // Revert to original state if error occurs (we'd need originalPosts here)
        // For now, reload from stream might be better
        emit(state.copyWith(error: failure.message));
      },
      (_) {
        // On success, keep the optimistic update
      },
    );
  }

  Future<void> _onDeletePost(
    DeletePostEvent event,
    Emitter<PostState> emit,
  ) async {
    // Optimistically remove from list
    final currentPosts = state.posts;
    final updatedPosts =
        currentPosts.where((p) => p.id != event.postId).toList();
    emit(state.copyWith(posts: updatedPosts));

    final result = await deletePost.call(params: event.postId);

    result.fold(
      (failure) {
        // Revert on failure
        emit(state.copyWith(posts: currentPosts, error: failure.message));
      },
      (_) {},
    );
  }

  Future<void> _onUpdatePost(
    UpdatePostEvent event,
    Emitter<PostState> emit,
  ) async {
    final result = await updatePost.call(
        params: UpdatePostParams(postId: event.postId, text: event.text));

    result.fold(
      (failure) => emit(state.copyWith(error: failure.message)),
      (_) {
        // Reload posts to get updated content
        add(LoadPostsEvent());
      },
    );
  }
}
