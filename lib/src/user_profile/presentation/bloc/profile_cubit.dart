import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:hexco_app/src/user_profile/domain/usecases/user_profile_usecase.dart';

import '../../../../service_locator.dart';
import '../../data/models/profile_model.dart';

part 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final UserProfileUseCase getProfileUseCase;
  ProfileCubit()
      : getProfileUseCase = sl<UserProfileUseCase>(),
        super(ProfileInitial());


  Future<void> getProfile(String userId) async {
    emit(ProfileLoading());
    final result = await getProfileUseCase.call(params: userId);
    result.fold(
          (failure) => emit(ProfileError(failure.message)),
          (profile) => emit(ProfileLoaded(profile)),
    );
  }

  Future<void> refreshProfile(String userId) async {
    await getProfile(userId);
  }

}
