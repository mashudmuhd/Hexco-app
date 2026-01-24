import 'package:dartz/dartz.dart';
import '../../../../common/failure.dart';
import '../entities/comment_entity.dart';

abstract class CommentRepository {
  Future<Either<Failure, void>> addComment(CommentEntity comment);
  Stream<Either<Failure, List<CommentEntity>>> getComments(String postId);
}
