import 'package:dartz/dartz.dart';
import 'package:hexco_app/common/failure.dart';

import '../../../../core/use_cases/use_case.dart';
import '../repository/post_repository.dart';


class ToggleLikeUseCase implements UseCase<void, ToggleLikeParams> {
  final PostRepository repository;

  ToggleLikeUseCase(this.repository);

  @override
  Future<Either<Failure, void>>call({ToggleLikeParams? params}) async {
    return await repository.toggleLike(params!.postId, params.userId);
  }
}

class ToggleLikeParams {
  final String postId;
  final String userId;

  ToggleLikeParams({
    required this.postId,
    required this.userId,
  });
}