import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/add_post_entity.dart';


class PostModel extends PostEntity {
  PostModel({
    required super.id,
    required super.userId,
    required super.userName,
    super.userAvatar,
    super.text,
    super.mediaUrl,
    required super.mediaType,
    super.thumbnailUrl,
    required super.timestamp,
    required super.isApproved,
    super.likes = const [],
    super.comments = 0,
  });

  // Add this factory constructor
  factory PostModel.fromEntity(PostEntity entity) {
    return PostModel(
      id: entity.id,
      userId: entity.userId,
      userName: entity.userName,
      userAvatar: entity.userAvatar,
      text: entity.text,
      mediaUrl: entity.mediaUrl,
      mediaType: entity.mediaType,
      thumbnailUrl: entity.thumbnailUrl,
      timestamp: entity.timestamp,
      isApproved: entity.isApproved,
      likes: entity.likes,
      comments: entity.comments,
    );
  }

  // Keep existing fromFirestore constructor
  factory PostModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PostModel(
      id: doc.id,
      userId: data['userId'],
      userName: data['userName'],
      userAvatar: data['userAvatar'],
      text: data['text'],
      mediaUrl: data['mediaUrl'],
      mediaType: data['mediaType'],
      thumbnailUrl: data['thumbnailUrl'],
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      isApproved: data['isApproved'] ?? false,
      likes: List<String>.from(data['likes'] ?? []),
      comments: data['comments'] ?? 0,
    );
  }

  PostEntity toEntity() {
    return PostEntity(
      id: id,
      userId: userId,
      userName: userName,
      userAvatar: userAvatar,
      text: text,
      mediaUrl: mediaUrl,
      mediaType: mediaType,
      thumbnailUrl: thumbnailUrl,
      timestamp: timestamp,
      isApproved: isApproved,
      likes: likes,
      comments: comments,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'userAvatar': userAvatar,
      'text': text,
      'mediaUrl': mediaUrl,
      'mediaType': mediaType,
      'thumbnailUrl': thumbnailUrl,
      'timestamp': Timestamp.fromDate(timestamp),
      'isApproved': isApproved,
      'likes': likes,
      'comments': comments,
    };
  }



}