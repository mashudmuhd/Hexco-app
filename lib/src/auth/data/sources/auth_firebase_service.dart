import 'dart:math';

import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hexco_app/common/failure.dart';
import 'package:hexco_app/core/configs/type_def.dart';
import 'package:hexco_app/src/auth/data/models/create_user_request.dart';
import 'package:logger/logger.dart';

abstract class AuthFirebaseService {
  ResultVoid signUp(CreateUserRequest createUserRequest);
  ResultVoid signIn(SiginInRequest siginInRequest);
}

class AuthFirebaseServiceImp extends AuthFirebaseService {
  @override
  ResultVoid signIn(SiginInRequest siginInRequest) async {
    try {
      //signim email and password
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: siginInRequest.email,
        password: siginInRequest.password,
      );
      //  success
      return const Right(null);
    } on FirebaseAuthException catch (e) {
      //  exceptions sign-in
      String message = _handleFirebaseAuthError(e);
      Logger().w(message);
      return Left(ServerFailure(message));
    }
  }

  @override
  ResultVoid signUp(CreateUserRequest createUserRequest) async {
    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: createUserRequest.email, password: createUserRequest.password);
      return const Right(null);
    } on FirebaseAuthException catch (e) {
      String message = _handleFirebaseAuthError(e);
      //  Logger().w(message);
      return Left(ServerFailure(message));
    }
  }

  // Error messages
  String _handleFirebaseAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-credential':
        return 'The credential is malformed or expired. Please try again.';
      case 'wrong-password':
        return 'Incorrect password, please re-enter it.';
      case 'user-not-found':
        return 'No user found with this email. Please sign up.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'invalid-email':
        return 'The email format is invalid.';
      default:
        return 'An unknown error occurred. Please check your credentials.';
    }
  }
}
