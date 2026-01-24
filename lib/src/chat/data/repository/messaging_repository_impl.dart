import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hexco_app/core/configs/type_def.dart';
import 'package:hexco_app/src/chat/data/model/message_model.dart';
import 'package:hexco_app/src/chat/data/sources/messaging_remote_data_source.dart';
import 'package:hexco_app/src/chat/domain/entities/conversation_entity.dart';
import 'package:hexco_app/src/chat/domain/entities/message_entity.dart';
import 'package:hexco_app/src/chat/domain/repository/messaging_repository.dart';

import 'package:dartz/dartz.dart';
import '../../../../service_locator.dart';

class MessagingRepositoryImpl extends MessagingRepository {
  @override
  ResultStream<List<MessageEntity>> getMessages(
      {required String otherUserId}) async {
    return Right(sl<MessagingRemoteDataSource>()
        .getMessages(
          otherUserId: otherUserId,
        )
        .map((models) => models.map((model) => model.toEntity()).toList()));
  }

  @override
  ResultVoid sendMessage(MessageEntity message) async {
    return await sl<MessagingRemoteDataSource>().sendMessage(
      MessageModel.fromEntity(message),
    );
  }

  @override
  ResultStream<List<ConversationEntity>> getConversations() async {
    return Right(sl<MessagingRemoteDataSource>()
        .getConversations()
        .asyncMap((dataList) async {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) return <ConversationEntity>[];
      if (dataList.isEmpty) return <ConversationEntity>[];

      // Fetch all conversations' user data in parallel with a shorter timeout
      final conversationFutures = dataList.map((data) async {
        try {
          final participants = List<String>.from(data['participants'] ?? []);

          var otherUserId = participants.firstWhere(
            (id) => id != currentUser.uid,
            orElse: () => '',
          );

          if (otherUserId.isEmpty && participants.isNotEmpty) {
            return null;
          }

          String? otherUserName;
          String? otherUserProfilePic;

          if (otherUserId.isNotEmpty) {
            try {
              final userData = await sl<MessagingRemoteDataSource>()
                  .getUserData(otherUserId)
                  .timeout(const Duration(seconds: 2));
              if (userData != null) {
                otherUserName = userData['fullName'];
                otherUserProfilePic = userData['profileImage'] ??
                    userData['profilePicture'] ??
                    userData['imageUrl'] ??
                    '';
              }
            } catch (e) {
              print(
                  'DEBUG: Timeout or error fetching user data for $otherUserId: $e');
            }
          }

          Timestamp? ts = data['lastTimestamp'] as Timestamp?;
          DateTime date = ts != null ? ts.toDate() : DateTime.now();

          return ConversationEntity(
            id: data['id'],
            participants: participants,
            lastMessage: data['lastMessage'] ?? '',
            lastTimestamp: date,
            lastMessageSender: '',
            unreadCount: data['unreadCount_${currentUser.uid}'] ?? 0,
            otherUserName: otherUserName ?? 'User',
            otherUserProfilePic: otherUserProfilePic ?? '',
          );
        } catch (e) {
          print('Error mapping conversation: $e');
          return null;
        }
      });

      final results = await Future.wait(conversationFutures);
      return results.whereType<ConversationEntity>().toList();
    }).handleError((error) {
      print('DEBUG: Stream error in getConversations: $error');
      return <ConversationEntity>[];
    }));
  }

  @override
  Future<void> markConversationAsRead(
      String conversationId, String userId) async {
    return await sl<MessagingRemoteDataSource>()
        .markConversationAsRead(conversationId, userId);
  }
}
