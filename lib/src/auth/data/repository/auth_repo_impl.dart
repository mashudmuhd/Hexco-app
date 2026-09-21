import 'package:dartz/dartz.dart';
import 'package:hexco_app/core/configs/type_def.dart';
import 'package:hexco_app/service_locator.dart';
import 'package:hexco_app/src/auth/data/models/create_user_request.dart';
import 'package:hexco_app/src/auth/data/sources/auth_firebase_service.dart';
import 'package:hexco_app/src/auth/domain/respository/auth_repository.dart';

class AuthRepositoryImpl extends AuthRepository {
  @override
  ResultVoid signIn(SiginInRequest signInRequest) async {
    var result = await sl<AuthFirebaseService>().signIn(signInRequest);
    return result;
  }

  @override
  ResultVoid signUp(CreateUserRequest createUserRequest) async {
    var result = await sl<AuthFirebaseService>().signUp(createUserRequest);
    return result;
  }

  @override
  ResultVoid logout() async {
    return await sl<AuthFirebaseService>().logout();
  }

  @override
  ResultVoid resetPassword(String email) async {
    return await sl<AuthFirebaseService>().sendPasswordResetEmail(email);
  }

  @override
  ResultVoid signInWithGoogle() async {
    return await sl<AuthFirebaseService>().signInWithGoogle();
  }

  @override
  ResultVoid signInWithFacebook() async {
    return await sl<AuthFirebaseService>().signInWithFacebook();
  }

  @override
  ResultVoid signInWithX() async {
    return await sl<AuthFirebaseService>().signInWithX();
  }

  @override
  ResultVoid deleteAccount() async {
    return await sl<AuthFirebaseService>().deleteAccount();
  }
}
