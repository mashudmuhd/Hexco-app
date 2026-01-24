import 'package:dartz/dartz.dart';
import 'package:hexco_app/common/failure.dart';
import 'package:hexco_app/core/use_cases/use_case.dart';
import 'package:hexco_app/src/add_post/domain/repository/post_repository.dart';

class DeletePostUseCase implements UseCase<Either<Failure, void>, String> {
  final PostRepository repository;

  DeletePostUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call({String? params}) async {
    return await repository.deletePost(params!);
  }
}
