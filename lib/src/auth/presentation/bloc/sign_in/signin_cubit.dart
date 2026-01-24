import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:hexco_app/core/validation.dart';
import 'package:hexco_app/service_locator.dart';

import '../../../data/models/create_user_request.dart';
import '../../../data/sources/auth_firebase_service.dart';
import '../../../domain/usecases/sigin_in.dart';
import '../../../domain/usecases/reset_password_usecase.dart'; // Correct import

part 'signin_state.dart';

class SigninCubit extends Cubit<SignInState> {
  final SignInUseCase signInUseCase;
  final ResetPasswordUseCase resetPasswordUseCase;
  final AuthFirebaseService authService;
  SigninCubit()
      : signInUseCase = sl<SignInUseCase>(),
        resetPasswordUseCase = sl<ResetPasswordUseCase>(),
        authService = sl<AuthFirebaseService>(),
        super(SignInInitial());

  Future<void> signIn(SiginInRequest request) async {
    emit(SignInLoading());
    final validationError = InputValidator.validateInputsForSignIn(
      request.email,
      request.password,
    );

    if (validationError != null) {
      emit(SignInFailure(validationError));
      return;
    }
    final result = await signInUseCase.call(params: request);
    result.fold(
      (failure) => emit(SignInFailure(failure.message)),
      (_) => emit(SignInSuccess()),
    );
  }

  // Added resetPassword method
  Future<void> resetPassword(String email) async {
    if (email.isEmpty || InputValidator.validateEmail(email) != null) {
      emit(const SignInFailure("Please enter a valid email address"));
      return;
    }

    emit(SignInLoading());
    final result = await resetPasswordUseCase.call(params: email);
    result.fold(
      (failure) => emit(SignInFailure(failure.message)),
      (_) => emit(PasswordResetSuccess()),
    );
  }
}
