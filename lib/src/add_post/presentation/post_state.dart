part of 'post_bloc.dart';

class PostState extends Equatable {
  final List<PostEntity> posts;
  final bool isLoading;
  final String? error;
  final bool postCreated;

  const PostState({
    this.posts = const [],
    this.isLoading = false,
    this.error,
    this.postCreated = false,
  });

  PostState copyWith({
    List<PostEntity>? posts,
    bool? isLoading,
    String? error,
    bool? postCreated,
  }) {
    return PostState(
      posts: posts ?? this.posts,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      postCreated: postCreated ?? this.postCreated,
    );
  }

  @override
  List<Object?> get props => [posts, isLoading, error, postCreated];
}

class PostInitial extends PostState {
  const PostInitial() : super();
}
