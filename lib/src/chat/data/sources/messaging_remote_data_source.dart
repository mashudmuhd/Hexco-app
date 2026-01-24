import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hexco_app/core/configs/type_def.dart';
import 'package:hexco_app/src/chat/data/model/message_model.dart';
import 'package:hexco_app/src/notifications/fcm_service.dart';

import '../../../../common/failure.dart';

abstract class MessagingRemoteDataSource {
  ResultVoid sendMessage(MessageModel message);
  Stream<List<MessageModel>> getMessages({
    required String otherUserId,
  });
  Stream<List<Map<String, dynamic>>> getConversations();
  Future<Map<String, dynamic>?> getUserData(String userId);
  Future<void> markConversationAsRead(String conversationId, String userId);
}

class MessagingRemoteDataSourceImpl implements MessagingRemoteDataSource {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  MessagingRemoteDataSourceImpl({
    required FirebaseFirestore firestore,
    required FirebaseAuth auth,
  })  : _firestore = firestore,
        _auth = auth;

  String _getConversationId(String userId1, String userId2) {
    final ids = [userId1, userId2]..sort();
    return ids.join('_');
  }

  @override
  Stream<List<MessageModel>> getMessages({required String otherUserId}) {
    try {
      final conversationId =
          _getConversationId(_auth.currentUser!.uid, otherUserId);
      return _firestore
          .collection('conversations')
          .doc(conversationId)
          .collection('messages')
          .orderBy('timestamp', descending: true)
          .snapshots()
          .map((snapshot) => snapshot.docs
              .map((doc) => MessageModel.fromFirestore(doc.data(), doc.id))
              .toList());
    } catch (e) {
      return Stream.error(
          ServerFailure('Failed to get messages: ${e.toString()}'));
    }
  }

  @override
  ResultVoid sendMessage(MessageModel message) async {
    try {
      // Create or update the parent conversation document
      final conversationId =
          _getConversationId(message.senderId, message.receiverId);
      final conversationDoc =
          _firestore.collection('conversations').doc(conversationId);
      final messagesCollection = conversationDoc.collection('messages');

      // Add message
      await messagesCollection.add(message.toMap());

      await conversationDoc.set({
        'participants': [message.senderId, message.receiverId],
        'lastMessage': message.content,
        'lastTimestamp': FieldValue.serverTimestamp(),
        'lastUpdated': FieldValue.serverTimestamp(),
        'unreadCount_${message.receiverId}': FieldValue.increment(1),
      }, SetOptions(merge: true));

      // Send notification to receiver
      await _sendMessageNotification(message);

      return const Right(null);
    } catch (e) {
      return Left(ServerFailure('Failed to send message: ${e.toString()}'));
    }
  }

  // Send push notification to receiver
  Future<void> _sendMessageNotification(MessageModel message) async {
    try {
      // Get sender's name
      final senderDoc =
          await _firestore.collection('users').doc(message.senderId).get();
      final senderName = senderDoc.data()?['fullName'] ?? 'Someone';

      // Get receiver's FCM token
      final receiverDoc =
          await _firestore.collection('users').doc(message.receiverId).get();
      final fcmToken = receiverDoc.data()?['fcmToken'];

      if (fcmToken != null) {
        final fcmService = FcmService();
        await fcmService.sendNotification(
          token: fcmToken,
          title: senderName,
          body: message.content,
          data: {
            'type': 'message',
            'senderId': message.senderId,
            'conversationId':
                _getConversationId(message.senderId, message.receiverId),
            'click_action': 'FLUTTER_NOTIFICATION_CLICK',
          },
        );
      }
    } catch (e) {
      print('Error sending notification: $e');
      // Don't throw error - notification failure shouldn't block message sending
    }
  }

  @override
  Stream<List<Map<String, dynamic>>> getConversations() {
    final userId = _auth.currentUser!.uid;
    return _firestore
        .collection('conversations')
        .where('participants', arrayContains: userId)
        .orderBy('lastTimestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data();
              return {
                ...data,
                'id': doc.id,
              };
            }).toList());
  }

  @override
  Future<Map<String, dynamic>?> getUserData(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      return doc.data();
    } catch (e) {
      print('Error fetching user data: $e');
      return null;
    }
  }

  @override
  Future<void> markConversationAsRead(
      String conversationId, String userId) async {
    try {
      await _firestore.collection('conversations').doc(conversationId).update({
        'unreadCount_$userId': 0,
      });
    } catch (e) {
      print('Error marking as read: $e');
    }
  }
}
