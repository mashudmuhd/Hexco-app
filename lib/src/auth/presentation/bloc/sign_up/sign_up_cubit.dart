

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:hexco_app/service_locator.dart';
import 'package:hexco_app/src/auth/data/models/create_user_request.dart';
import '../../../../../core/validation.dart';
import '../../../domain/usecases/sign_up.dart';

part 'sign_up_state.dart';

class SignUpCubit extends Cubit<SignUpState> {
  final SignUpUseCase signUpUseCase;
  SignUpCubit() :signUpUseCase = sl<SignUpUseCase>(), super(SignUpInitial());




  Future<void> signUp(CreateUserRequest request, String confirmPassword) async {
   final validationError = InputValidator.validateInputsForSignUp(
      request.email,
      request.password,
      confirmPassword,
    );
     if (validationError != null) {
      emit(SignUpFailure(validationError));
      return;
    }

    emit(SignUpLoading());
    var result = await signUpUseCase.call(params: request);
    result.fold(
      (failure) => emit(SignUpFailure(failure.message)),
      (_) => emit(SignUpSuccess()),
    );
  }


}
