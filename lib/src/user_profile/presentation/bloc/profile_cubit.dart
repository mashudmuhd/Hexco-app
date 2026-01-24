import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:hexco_app/src/user_profile/domain/usecases/user_profile_usecase.dart';
import 'package:hexco_app/src/user_profile/domain/usecases/update_profile_usecase.dart';

import '../../../../service_locator.dart';
import '../../data/models/profile_model.dart';

part 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final UserProfileUseCase getProfileUseCase;
  final UpdateProfileUseCase updateProfileUseCase;

  ProfileCubit()
      : getProfileUseCase = sl<UserProfileUseCase>(),
        updateProfileUseCase = sl<UpdateProfileUseCase>(),
        super(ProfileInitial());

  Future<void> getProfile(String userId) async {
    emit(ProfileLoading());
    final result = await getProfileUseCase.call(params: userId);
    result.fold(
      (failure) => emit(ProfileError(failure.message)),
      (profile) => emit(ProfileLoaded(profile)),
    );
  }

  Future<void> updateProfile(ProfileModel profile) async {
    // We don't necessarily want to emit loading if we want to stay on the same page
    // or we might want a specific 'UpdateLoading' state.
    // Let's use ProfileLoading for now or just wait for the result.
    final result = await updateProfileUseCase.call(params: profile);
    result.fold(
      (failure) => emit(ProfileError(failure.message)),
      (_) {
        // After updating, we can either re-fetch or just emit the updated profile
        emit(ProfileLoaded(profile));
      },
    );
  }

  Future<void> refreshProfile(String userId) async {
    await getProfile(userId);
  }

  void reset() {
    emit(ProfileInitial());
  }
}
