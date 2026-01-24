// post_event.dart
part of 'post_bloc.dart';

abstract class PostEvent extends Equatable {
  const PostEvent();

  @override
  List<Object> get props => [];
}

class LoadPostsEvent extends PostEvent {}

class CreatePostEvent extends PostEvent {
  final String? text;
  final String? filePath;
  final bool isVideo;
  final String userId;
  const CreatePostEvent({
    this.text,
    this.filePath,
    required this.isVideo,
    required this.userId,
  });

  @override
  List<Object> get props => [isVideo, userId];
}

class ToggleLikeEvent extends PostEvent {
  final String postId;

  const ToggleLikeEvent({required this.postId});

  @override
  List<Object> get props => [postId];
}

class ResetPostEvent extends PostEvent {}

class DeletePostEvent extends PostEvent {
  final String postId;
  const DeletePostEvent(this.postId);
  @override
  List<Object> get props => [postId];
}

class UpdatePostEvent extends PostEvent {
  final String postId;
  final String text;
  const UpdatePostEvent(this.postId, this.text);
  @override
  List<Object> get props => [postId, text];
}
