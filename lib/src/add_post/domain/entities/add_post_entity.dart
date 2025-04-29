class PostEntity {
  final String id;
  final String userId;
  final String userName;
  final String? userAvatar;
  final String? text;
  final String? mediaUrl;
  final String mediaType;
  final String? thumbnailUrl;
  final DateTime timestamp;
  final bool isApproved;
  final List<String> likes;
  final int comments;

  PostEntity({
    required this.id,
    required this.userId,
    required this.userName,
    this.userAvatar,
    this.text,
    this.mediaUrl,
    required this.mediaType,
    this.thumbnailUrl,
    required this.timestamp,
    required this.isApproved,
    this.likes = const [],
    this.comments = 0,
  });
}