import 'package:hexco_app/core/configs/type_def.dart';

import '../../data/models/profile_model.dart';

abstract class ProfileRepository{
  ResultFuture<ProfileModel> getProfile(String userId);
  ResultVoid updateProfile(ProfileModel profile);
}