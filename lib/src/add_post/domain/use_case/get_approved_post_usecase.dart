import 'package:dartz/dartz.dart';
import 'package:hexco_app/core/use_cases/use_case.dart';
import 'package:hexco_app/src/add_post/data/models/post_model.dart';

import '../../../../common/failure.dart';
import '../entities/add_post_entity.dart';
import '../repository/post_repository.dart';


class GetApprovedPostsUseCase implements UseCase<Stream<Either<Failure, List<PostEntity>>>, NoParams> {
  final PostRepository repository;

  GetApprovedPostsUseCase(this.repository);

  @override
  Future<Stream<Either<Failure, List<PostEntity>>>> call({NoParams?  params}) async {
    return repository.getApprovedPosts();
  }
}

// core/use_cases/no_params.dart
class NoParams {
  const NoParams();
}

