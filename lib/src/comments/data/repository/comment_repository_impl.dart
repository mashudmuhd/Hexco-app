import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:hexco_app/common/failure.dart';
import 'package:hexco_app/src/comments/domain/entities/comment_entity.dart';
import 'package:hexco_app/src/comments/domain/repository/comment_repository.dart';
import 'package:hexco_app/src/comments/data/models/comment_model.dart';
import 'package:hexco_app/src/comments/data/sources/comment_remote_data_source.dart';

class CommentRepositoryImpl implements CommentRepository {
  final CommentRemoteDataSource remoteDataSource;

  CommentRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, void>> addComment(CommentEntity comment) async {
    try {
      final commentModel = CommentModel(
        id: comment.id,
        postId: comment.postId,
        userId: comment.userId,
        userName: comment.userName,
        userAvatar: comment.userAvatar,
        text: comment.text,
        timestamp: comment.timestamp,
      );
      await remoteDataSource.addComment(commentModel);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Stream<Either<Failure, List<CommentEntity>>> getComments(String postId) {
    return remoteDataSource
        .getComments(postId)
        .map<Either<Failure, List<CommentEntity>>>(
          (comments) => Right(comments.cast<CommentEntity>()),
        )
        .handleError((e) => Left(DatabaseFailure(e.toString())));
  }
}
