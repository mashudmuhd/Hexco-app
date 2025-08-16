import 'package:dartz/dartz.dart';
import 'package:hexco_app/common/failure.dart';
import 'package:hexco_app/core/configs/type_def.dart';
import 'package:hexco_app/core/use_cases/use_case.dart';
import 'package:hexco_app/service_locator.dart';
import 'package:hexco_app/src/chat/domain/entities/message_entity.dart';
import 'package:hexco_app/src/chat/domain/repository/messaging_repository.dart';

class GetMessagesUseCase implements UseCase<Either<Failure, ResultStream<List<MessageEntity>>>, GetMessagesParams> {
  @override
  Future<Either<Failure, ResultStream<List<MessageEntity>>>> call({GetMessagesParams? params}) async {
    if (params == null) {
      return const Left(InvalidParamsFailure('Parameters cannot be null'));
    }
    
    if (params.otherUserId.isEmpty) {
      return const Left(InvalidParamsFailure('User IDs cannot be empty'));
    }

    try {
      final stream = sl<MessagingRepository>().getMessages(
        otherUserId: params.otherUserId,
      );
      return Right(stream);
    } catch (e) {
      return Left(ServerFailure('Failed to get messages: ${e.toString()}'));
    }
  }
}

class GetMessagesParams {
  final String otherUserId;
  

  const GetMessagesParams({
    required this.otherUserId,
  
  });
}