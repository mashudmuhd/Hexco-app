import 'package:dartz/dartz.dart';
import 'package:hexco_app/common/failure.dart';
import 'package:hexco_app/core/use_cases/use_case.dart';
import 'package:hexco_app/src/add_post/domain/repository/post_repository.dart';

class UpdatePostParams {
  final String postId;
  final String text;

  UpdatePostParams({required this.postId, required this.text});
}

class UpdatePostUseCase
    implements UseCase<Either<Failure, void>, UpdatePostParams> {
  final PostRepository repository;

  UpdatePostUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call({UpdatePostParams? params}) async {
    return await repository.updatePost(params!.postId, params.text);
  }
}
