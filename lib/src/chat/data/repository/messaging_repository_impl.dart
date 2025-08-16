import 'package:hexco_app/core/configs/type_def.dart';
import 'package:hexco_app/src/chat/data/model/message_model.dart';
import 'package:hexco_app/src/chat/data/sources/messaging_remote_data_source.dart';
import 'package:hexco_app/src/chat/domain/entities/conversation_entity.dart';
import 'package:hexco_app/src/chat/domain/entities/message_entity.dart';
import 'package:hexco_app/src/chat/domain/repository/messaging_repository.dart';

import '../../../../service_locator.dart';

class MessagingRepositoryImpl extends MessagingRepository {
  @override
  ResultStream<List<MessageEntity>> getMessages({ required String otherUserId}) {
  return sl<MessagingRemoteDataSource>().getMessages(
      otherUserId: otherUserId,
    ).map((models) => models.map((model) => model.toEntity()).toList());
  }
  @override
  ResultVoid sendMessage(MessageEntity message)async {
     return await sl<MessagingRemoteDataSource>().sendMessage(
      MessageModel.fromEntity(message),
    );
  }

  @override
  ResultStream<List<ConversationEntity>> getConversations() {
    // TODO: implement getConversations
    throw UnimplementedError();
  }
  
}