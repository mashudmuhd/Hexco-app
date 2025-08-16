import 'package:dartz/dartz.dart';
import 'package:hexco_app/common/failure.dart';
import 'package:hexco_app/core/use_cases/use_case.dart';
import 'package:hexco_app/service_locator.dart';
import 'package:hexco_app/src/chat/domain/entities/message_entity.dart';
import 'package:hexco_app/src/chat/domain/repository/messaging_repository.dart';


class SendMessageUseCase implements UseCase<Either<Failure, void>, MessageEntity> {
  
  @override
  Future<Either<Failure, void>> call({MessageEntity? params}) async {
    if (params == null) {
      return const Left(InvalidParamsFailure('Message cannot be null'));
    }
    
    if (params.content.isEmpty) {
      return const Left(InvalidParamsFailure('Message content cannot be empty'));
    }
    
    if (params.senderId.isEmpty || params.receiverId.isEmpty) {
      return const Left(InvalidParamsFailure('Invalid participant IDs'));
    }
    
    try {
      return await sl<MessagingRepository>().sendMessage(params);
    } catch (e) {
      return Left (ServerFailure('Failed to send message: ${e.toString()}'));
    }
  }
}