import 'package:dartz/dartz.dart';
import 'package:hexco_app/src/add_post/data/models/post_model.dart';

import '../../../../common/failure.dart';
import '../entities/add_post_entity.dart';

abstract class PostRepository {
  Future<Either<Failure, String>> uploadMedia({
    required String filePath,
    required String userId,
    required bool isVideo,
  });

  Future<Either<Failure, void>> createPost(PostEntity post);

  Stream<Either<Failure, List<PostEntity>>> getApprovedPosts();

  Future<Either<Failure, void>> toggleLike(String postId, String userId);

  Stream<Either<Failure, List<PostEntity>>> getUserPosts(String userId);

  Future<Either<Failure, void>> deletePost(String postId);

  Future<Either<Failure, void>> updatePost(String postId, String text);
}
