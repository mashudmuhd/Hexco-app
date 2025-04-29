import 'package:dartz/dartz.dart';
import 'package:hexco_app/common/failure.dart';
import 'package:hexco_app/core/use_cases/use_case.dart';
import 'package:hexco_app/src/add_post/domain/entities/add_post_entity.dart';
import 'package:hexco_app/src/add_post/domain/repository/post_repository.dart';

class CreatePostUseCase implements UseCase<Either<Failure, void>, PostEntity> {
  final PostRepository repository;

  CreatePostUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call({PostEntity? params}) async {
    return await repository.createPost(params!);
  }
}