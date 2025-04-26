import 'package:dartz/dartz.dart';
import 'package:hexco_app/core/use_cases/use_case.dart';
import 'package:hexco_app/src/user_profile/domain/repository/profile_repository.dart';

import '../../../../core/auth_service.dart';
import '../../../../service_locator.dart';
import '../../../auth/domain/respository/auth_repository.dart';

class UserProfileUseCase implements UseCase<Either,void>{
  @override
  Future<Either> call({void params})async {
    // Get the user ID from AuthService
    final authService = sl<AuthService>();
    final userId = authService.getUserId();
    print(userId);
    if (userId == null) {
      // Handle case where user ID is not available
      return const Left('User ID not found');
    }
    return await sl<ProfileRepository>().getProfile(userId);
  }

}