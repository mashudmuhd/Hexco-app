import 'package:hexco_app/core/configs/type_def.dart';
import 'package:hexco_app/src/user_profile/data/models/profile_model.dart';
import 'package:hexco_app/src/user_profile/data/sources/get_profile_data_source.dart';
import 'package:hexco_app/src/user_profile/domain/repository/profile_repository.dart';

import '../../../../service_locator.dart';

class ProfileRepositoryImpl extends ProfileRepository {
  @override
  ResultFuture<ProfileModel> getProfile(String userId) async {
    var result = await sl<GetProfileDataSource>().getUser(userId);
    return result;
  }

  @override
  ResultVoid updateProfile(ProfileModel profile) async {
    return await sl<GetProfileDataSource>().updateProfile(profile);
  }
}
