import 'package:dartz/dartz.dart';
import 'package:hexco_app/common/failure.dart';
import 'package:hexco_app/core/use_cases/use_case.dart';
import 'package:hexco_app/src/comments/domain/entities/comment_entity.dart';
import 'package:hexco_app/src/comments/domain/repository/comment_repository.dart';

class AddCommentUseCase implements UseCase<void, CommentEntity> {
  final CommentRepository repository;

  AddCommentUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call({CommentEntity? params}) {
    return repository.addComment(params!);
  }
}

class GetCommentsUseCase {
  final CommentRepository repository;

  GetCommentsUseCase(this.repository);

  Stream<Either<Failure, List<CommentEntity>>> call(String postId) {
    return repository.getComments(postId);
  }
}
