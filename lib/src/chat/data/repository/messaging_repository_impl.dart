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
      if (currentUser == null) return [];

      List<ConversationEntity> conversations = [];
      for (var data in dataList) {
        try {
          final participants = List<String>.from(data['participants'] ?? []);
          print('DEBUG: Processing conversation ${data['id']}');
          print('DEBUG: Participants: $participants');
          print('DEBUG: Current User: ${currentUser.uid}');

          var otherUserId = participants.firstWhere(
            (id) => id != currentUser.uid,
            orElse: () => '',
          );

          // Handle self-chat (if all participants are the current user)
          if (otherUserId.isEmpty && participants.isNotEmpty) {
            // specific logic: User requested to PREVENT showing same user.
            // So we skip adding this conversation.
            continue;
          }
          print('DEBUG: Resolved otherUserId: $otherUserId');

          String? otherUserName;
          String? otherUserProfilePic;

          if (otherUserId.isNotEmpty) {
            final userData =
                await sl<MessagingRemoteDataSource>().getUserData(otherUserId);
            print('DEBUG: UserData for $otherUserId: $userData');

            if (userData != null) {
              otherUserName = userData['fullName'];
              otherUserProfilePic = userData['profilePicture'];
            }
          }

          Timestamp? ts = data['lastTimestamp'] as Timestamp?;
          DateTime date = ts != null ? ts.toDate() : DateTime.now();

          conversations.add(ConversationEntity(
            id: data['id'],
            participants: participants,
            lastMessage: data['lastMessage'] ?? '',
            lastTimestamp: date,
            lastMessageSender: '',
            unreadCount: data['unreadCount_${currentUser.uid}'] ?? 0,
            otherUserName: otherUserName ?? 'Unknown User',
            otherUserProfilePic: otherUserProfilePic ?? '',
          ));
        } catch (e) {
          print('Error mapping conversation: $e');
        }
      }
      return conversations;
    }));
  }

  @override
  Future<void> markConversationAsRead(
      String conversationId, String userId) async {
    return await sl<MessagingRemoteDataSource>()
        .markConversationAsRead(conversationId, userId);
  }
}
