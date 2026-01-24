import 'package:dartz/dartz.dart';
import 'package:hexco_app/core/use_cases/use_case.dart';
import 'package:hexco_app/src/user_profile/data/models/profile_model.dart';
import 'package:hexco_app/src/user_profile/domain/repository/profile_repository.dart';

import '../../../../service_locator.dart';

class UpdateProfileUseCase implements UseCase<Either, ProfileModel> {
  @override
  Future<Either> call({ProfileModel? params}) async {
    return await sl<ProfileRepository>().updateProfile(params!);
  }
}
