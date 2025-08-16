  import 'package:cloud_firestore/cloud_firestore.dart';
  import 'package:hexco_app/src/chat/domain/entities/message_entity.dart';

  class MessageModel extends MessageEntity {
    MessageModel({
      required super.id,
      required super.senderId,
      required super.receiverId,
      required super.content,
      required super.timestamp,
      required super.status,
    });

    factory MessageModel.fromFirestore(Map<String, dynamic> data, String id) {
      return MessageModel(
        id: id,
        senderId: data['senderId'],
        receiverId: data['receiverId'],
        content: data['content'],
        timestamp: (data['timestamp'] as Timestamp).toDate(),
        status: data['status'] ?? 'sent',
      );
    }

    factory MessageModel.fromEntity(MessageEntity entity) {
      return MessageModel(
        id: entity.id,
        senderId: entity.senderId,
        receiverId: entity.receiverId,
        content: entity.content,
        timestamp: entity.timestamp,
        status: entity.status,
      );
    }

    Map<String, dynamic> toMap() {
      return {
        'senderId': senderId,
        'receiverId': receiverId,
        'content': content,
        'timestamp': timestamp,
        'status': status,
      };
    }

    // Convert to entity
    MessageEntity toEntity() {
      return MessageEntity(
        id: id,
        senderId: senderId,
        receiverId: receiverId,
        content: content,
        timestamp: timestamp,
        status: status,
      );
    }
  }