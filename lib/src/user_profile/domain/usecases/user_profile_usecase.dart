import 'package:dartz/dartz.dart';
import 'package:hexco_app/common/failure.dart';
import 'package:hexco_app/core/use_cases/use_case.dart';
import 'package:hexco_app/src/user_profile/domain/repository/profile_repository.dart';

import '../../../../core/auth_service.dart';
import '../../../../service_locator.dart';
import '../../../auth/domain/respository/auth_repository.dart';

class UserProfileUseCase implements UseCase<Either, String> {
  @override
  Future<Either> call({String? params}) async {
    if (params == null || params.isEmpty) {
      return const Left(ServerFailure('User ID cannot be empty'));
    }
    String userId = params;
    return await sl<ProfileRepository>().getProfile(userId);
  }
}
