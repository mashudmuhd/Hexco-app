// src/chat/domain/use_cases/get_conversations_usecase.dart
import 'package:dartz/dartz.dart';
import 'package:hexco_app/common/failure.dart';
import 'package:hexco_app/core/use_cases/use_case.dart';
import 'package:hexco_app/src/chat/domain/entities/conversation_entity.dart';
import 'package:hexco_app/src/chat/domain/repository/messaging_repository.dart';

import 'package:hexco_app/core/configs/type_def.dart';

class GetConversationsUseCase
    implements
        UseCase<Either<Failure, Stream<List<ConversationEntity>>>, NoParams> {
  final MessagingRepository repository;

  GetConversationsUseCase(this.repository);

  @override
  ResultStream<List<ConversationEntity>> call({NoParams? params}) async {
    // Directly return the stream from the repository
    return repository.getConversations();
  }
}

class NoParams {
  const NoParams();
}
