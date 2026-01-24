import 'package:dartz/dartz.dart';

import '../../../../common/failure.dart';
import '../../../../core/use_cases/use_case.dart';
import '../repository/post_repository.dart';

class UploadMediaUseCase
    implements UseCase<Either<Failure, String>, UploadMediaParams> {
  final PostRepository repository;
  UploadMediaUseCase(this.repository);

  @override
  Future<Either<Failure, String>> call({UploadMediaParams? params}) async {
    return await repository.uploadMedia(
      filePath: params!.filePath,
      userId: params.userId,
      isVideo: params.isVideo,
    );
  }
}

class UploadMediaParams {
  final String filePath;
  final String userId;
  final bool isVideo;

  UploadMediaParams({
    required this.filePath,
    required this.userId,
    required this.isVideo,
  });
}
