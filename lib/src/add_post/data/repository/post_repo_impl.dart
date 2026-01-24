import 'dart:async';

import 'package:dartz/dartz.dart';

import '../../../../common/failure.dart';
import '../../domain/entities/add_post_entity.dart';
import '../../domain/repository/post_repository.dart';
import '../models/post_model.dart';
import '../sources/remote_data_sources.dart';

class PostRepositoryImpl implements PostRepository {
  final PostRemoteDataSource remoteDataSource;

  PostRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, String>> uploadMedia({
    required String filePath,
    required String userId,
    required bool isVideo,
  }) async {
    try {
      final url = await remoteDataSource.uploadMedia(
        filePath: filePath,
        userId: userId,
        isVideo: isVideo,
      );
      return Right(url);
    } on Failure catch (e) {
      return Left(e);
    }
  }

  @override
  Future<Either<Failure, void>> createPost(PostEntity post) async {
    try {
      await remoteDataSource.createPost(PostModel.fromEntity(post));
      return const Right(null);
    } on Failure catch (e) {
      return Left(e);
    }
  }

  @override
  Future<Either<Failure, void>> toggleLike(String postId, String userId) async {
    try {
      await remoteDataSource.toggleLike(postId, userId);
      return const Right(null);
    } on Failure catch (e) {
      return Left(e);
    }
  }

  @override
  Stream<Either<Failure, List<PostEntity>>> getApprovedPosts() {
    return remoteDataSource.getApprovedPosts().transform(
          StreamTransformer<List<PostEntity>,
              Either<Failure, List<PostEntity>>>.fromHandlers(
            handleData: (posts, sink) => sink.add(Right(posts)),
            handleError: (error, stackTrace, sink) {
              sink.add(Left(
                  error is Failure ? error : ServerFailure(error.toString())));
            },
          ),
        );
  }

  @override
  Stream<Either<Failure, List<PostEntity>>> getUserPosts(String userId) {
    return remoteDataSource.getUserPosts(userId).transform(
          StreamTransformer<List<PostEntity>,
              Either<Failure, List<PostEntity>>>.fromHandlers(
            handleData: (posts, sink) => sink.add(Right(posts)),
            handleError: (error, stackTrace, sink) {
              sink.add(Left(
                  error is Failure ? error : ServerFailure(error.toString())));
            },
          ),
        );
  }

  @override
  Future<Either<Failure, void>> deletePost(String postId) async {
    try {
      await remoteDataSource.deletePost(postId);
      return const Right(null);
    } on Failure catch (e) {
      return Left(e);
    }
  }

  @override
  Future<Either<Failure, void>> updatePost(String postId, String text) async {
    try {
      await remoteDataSource.updatePost(postId, text);
      return const Right(null);
    } on Failure catch (e) {
      return Left(e);
    }
  }
}
