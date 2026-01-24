import 'package:dartz/dartz.dart';
import 'package:hexco_app/core/use_cases/use_case.dart';
import 'package:hexco_app/src/add_post/domain/entities/add_post_entity.dart';
import 'package:hexco_app/src/add_post/domain/repository/post_repository.dart';

import '../../../../common/failure.dart';

class GetUserPostsUseCase
    implements UseCase<Stream<Either<Failure, List<PostEntity>>>, String> {
  final PostRepository repository;

  GetUserPostsUseCase(this.repository);

  @override
  Future<Stream<Either<Failure, List<PostEntity>>>> call(
      {String? params}) async {
    return repository.getUserPosts(params!);
  }
}
