import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hexco_app/core/configs/type_def.dart';
import 'package:hexco_app/src/chat/data/model/message_model.dart';

import '../../../../common/failure.dart';

abstract class MessagingRemoteDataSource {
  ResultVoid sendMessage(MessageModel message);
  ResultStream<List<MessageModel>> getMessages({
    required String otherUserId,
  });
  Stream<List<Map<String, dynamic>>> getConversations();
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
          .orderBy('timestamp', descending: false)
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
        'lastTimestamp': message.timestamp,
        'lastUpdated': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      return const Right(null);
    } catch (e) {
      return Left(ServerFailure('Failed to send message: ${e.toString()}'));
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
}
