import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:hexco_app/common/failure.dart';
import 'package:hexco_app/src/add_post/domain/entities/add_post_entity.dart';
import 'package:hexco_app/src/add_post/domain/use_case/get_user_posts_usecase.dart';
import 'package:hexco_app/src/add_post/presentation/user_posts_state.dart';

class UserPostsCubit extends Cubit<UserPostsState> {
  final GetUserPostsUseCase getUserPostsUseCase;

  StreamSubscription? _subscription;

  UserPostsCubit({required this.getUserPostsUseCase})
      : super(UserPostsInitial());

  Future<void> loadUserPosts(String userId) async {
    print('📥 UserPostsCubit: loadUserPosts called for userId: $userId');
    final currentPosts = state is UserPostsLoaded
        ? (state as UserPostsLoaded).posts
        : (state is UserPostsError
            ? (state as UserPostsError).posts
            : <PostEntity>[]);

    if (currentPosts.isEmpty) {
      print('🔄 UserPostsCubit: No cached posts, emitting loading state');
      emit(UserPostsLoading());
    }

    try {
      await _subscription?.cancel();
      print('🔄 UserPostsCubit: Calling getUserPostsUseCase...');
      final stream = await getUserPostsUseCase.call(params: userId);
      _subscription = stream.listen((result) {
        if (isClosed) return;
        result.fold(
          (failure) {
            print('❌ UserPostsCubit: Error loading posts: ${failure.message}');
            emit(UserPostsError(failure.message, posts: currentPosts));
          },
          (posts) {
            print('✅ UserPostsCubit: Loaded ${posts.length} posts');
            emit(UserPostsLoaded(posts));
          },
        );
      });
    } catch (e) {
      print('❌ UserPostsCubit: Exception: $e');
      if (!isClosed) emit(UserPostsError(e.toString(), posts: currentPosts));
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
