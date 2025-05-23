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

part 'post_event.dart';
part 'post_state.dart';

class PostBloc extends Bloc<PostEvent, PostState> {
  final GetApprovedPostsUseCase getPosts;
  final UploadMediaUseCase uploadMedia;
  final CreatePostUseCase createPost;
  final ToggleLikeUseCase toggleLike;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  PostBloc({
    required this.getPosts,
    required this.uploadMedia,
    required this.createPost,
    required this.toggleLike,
}) : super(PostInitial()) {
    on<LoadPostsEvent>(_onLoadPosts);
    on<CreatePostEvent>(_onCreatePost);
    on<ToggleLikeEvent>(_onToggleLike);
  }


  Future<void> _onLoadPosts(
      LoadPostsEvent event,
      Emitter<PostState> emit,
      ) async {
    emit(PostLoading());

    try {
      final stream = await getPosts.call(params: const NoParams());

      await emit.forEach<Either<Failure, List<PostEntity>>>(
        stream,
        onData: (either) {
          return either.fold(
                (failure) => PostError(failure.message),
                (posts) => PostLoaded(posts),
          );
        },
      );
    } catch (e) {
      emit(PostError(e.toString()));
    }
  }





  Future<void> _onCreatePost(
      CreatePostEvent event,
      Emitter<PostState> emit,
      ) async {
    emit(PostLoading());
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

        uploadResult.fold(
              (failure) => emit(PostError(failure.message)),
              (url) => mediaUrl = url,
        );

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

      final result = await createPost.call(params:newPost);
      result.fold(
            (failure) => emit(PostError(failure.message)),
            (_) => emit(PostCreated()),
      );
    } catch (e) {
      emit(PostError('Failed to create post: $e'));
    }
  }


  Future<void> _onToggleLike(
      ToggleLikeEvent event,
      Emitter<PostState> emit,
      ) async {
    final userId = _auth.currentUser!.uid;

    // Save current posts if we're in PostLoaded state
    List<PostEntity>? currentPosts;
    if (state is PostLoaded) {
      currentPosts = (state as PostLoaded).posts;

      // Optimistic update - modify the local post list
      final updatedPosts = currentPosts.map((post) {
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

      emit(PostLoaded(updatedPosts));
    }

    // Make the API call
    final result = await toggleLike.call(
      params: ToggleLikeParams(postId: event.postId, userId: userId),
    );

    result.fold(
          (failure) {
        // Revert to original state if error occurs
        if (currentPosts != null) {
          emit(PostLoaded(currentPosts!));
        }
        emit(PostError(failure.message));
      },
          (_) {
        // On success, keep the optimistic update
        // Optionally, you could refresh the posts here:
        // add(LoadPostsEvent());
      },
    );
  }

}
