import 'package:equatable/equatable.dart';

class CommentEntity extends Equatable {
  final String id;
  final String postId;
  final String userId;
  final String userName;
  final String? userAvatar;
  final String text;
  final DateTime timestamp;

  const CommentEntity({
    required this.id,
    required this.postId,
    required this.userId,
    required this.userName,
    this.userAvatar,
    required this.text,
    required this.timestamp,
  });

  @override
  List<Object?> get props =>
      [id, postId, userId, userName, userAvatar, text, timestamp];
}
