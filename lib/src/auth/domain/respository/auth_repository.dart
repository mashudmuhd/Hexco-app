import 'package:hexco_app/core/configs/type_def.dart';
import 'package:hexco_app/src/auth/data/models/create_user_request.dart';

abstract class AuthRepository {
  ResultVoid signUp(CreateUserRequest createUserRequest);
  ResultVoid signIn(SiginInRequest siginInRequest);
  ResultVoid signInWithGoogle();
  ResultVoid signInWithFacebook();
  ResultVoid signInWithX();
  ResultVoid logout();
  ResultVoid resetPassword(String email);
  ResultVoid deleteAccount();
}
