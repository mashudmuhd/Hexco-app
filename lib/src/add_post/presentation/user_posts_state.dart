import 'package:equatable/equatable.dart';
import 'package:hexco_app/src/add_post/domain/entities/add_post_entity.dart';

abstract class UserPostsState extends Equatable {
  const UserPostsState();

  @override
  List<Object> get props => [];
}

class UserPostsInitial extends UserPostsState {}

class UserPostsLoading extends UserPostsState {}

class UserPostsLoaded extends UserPostsState {
  final List<PostEntity> posts;

  const UserPostsLoaded(this.posts);

  @override
  List<Object> get props => [posts];
}

class UserPostsError extends UserPostsState {
  final String message;
  final List<PostEntity> posts;

  const UserPostsError(this.message, {this.posts = const []});

  @override
  List<Object> get props => [message, posts];
}
