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

  // Add this copyWith method
  PostEntity copyWith({
    String? id,
    String? userId,
    String? userName,
    String? userAvatar,
    String? text,
    String? mediaUrl,
    String? mediaType,
    String? thumbnailUrl,
    DateTime? timestamp,
    bool? isApproved,
    List<String>? likes,
    int? comments,
  }) {
    return PostEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userAvatar: userAvatar ?? this.userAvatar,
      text: text ?? this.text,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      mediaType: mediaType ?? this.mediaType,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      timestamp: timestamp ?? this.timestamp,
      isApproved: isApproved ?? this.isApproved,
      likes: likes ?? this.likes,
      comments: comments ?? this.comments,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userAvatar': userAvatar,
      'text': text,
      'mediaUrl': mediaUrl,
      'mediaType': mediaType,
      'thumbnailUrl': thumbnailUrl,
      'timestamp': timestamp.toIso8601String(),
      'isApproved': isApproved,
      'likes': likes,
      'comments': comments,
    };
  }

  factory PostEntity.fromMap(Map<String, dynamic> map) {
    return PostEntity(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      userAvatar: map['userAvatar'],
      text: map['text'],
      mediaUrl: map['mediaUrl'],
      mediaType: map['mediaType'] ?? 'image',
      thumbnailUrl: map['thumbnailUrl'],
      timestamp: DateTime.parse(map['timestamp']),
      isApproved: map['isApproved'] ?? false,
      likes: List<String>.from(map['likes'] ?? []),
      comments: map['comments'] ?? 0,
    );
  }
}
