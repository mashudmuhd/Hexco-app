import 'package:hexco_app/core/configs/type_def.dart';
import 'package:hexco_app/src/chat/domain/entities/conversation_entity.dart';
import '../entities/message_entity.dart';

abstract class MessagingRepository {
  ResultVoid sendMessage(MessageEntity message);
  ResultStream<List<MessageEntity>> getMessages({
    required String otherUserId,
  });
  ResultStream<List<ConversationEntity>> getConversations();
  Future<void> markConversationAsRead(String conversationId, String userId);
}
