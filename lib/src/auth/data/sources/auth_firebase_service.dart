import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hexco_app/common/failure.dart';
import 'package:hexco_app/core/configs/type_def.dart';
import 'package:hexco_app/service_locator.dart';
import 'package:hexco_app/src/auth/data/models/create_user_request.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/auth_service.dart';

abstract class AuthFirebaseService {
  ResultVoid signUp(CreateUserRequest createUserRequest);
  ResultVoid signIn(SiginInRequest siginInRequest);
  ResultVoid logout();
}

class AuthFirebaseServiceImp extends AuthFirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  @override
  ResultVoid signIn(SiginInRequest siginInRequest) async {
    try {
      //signim email and password
     final userCredential= await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: siginInRequest.email,
        password: siginInRequest.password,
      );
      // Save user ID and login status
     final authService = sl<AuthService>();
     await authService.setUserId(userCredential.user!.uid);
     await authService.setLoggedIn(true);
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
      // 1. Create user in Firebase Authentication
     final userDetails = await _auth.createUserWithEmailAndPassword(
          email: createUserRequest.email, password: createUserRequest.password);
     // 2. Get the UID from the newly created user
     final String uid = userDetails.user!.uid;
     // 3. Prepare user data for Firestore
     final userData = {
       'uid': uid,
       'fullName': createUserRequest.fullName,
       'email': createUserRequest.email,
       'skill':createUserRequest.skill,
       'createdAt': FieldValue.serverTimestamp(),
       'updatedAt': FieldValue.serverTimestamp(),
     };

     //  Create user document in Firestore
     await _firestore.collection('users').doc(uid).set(userData);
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
        return 'This user account has bxeen disabled.';
      case 'invalid-email':
        return 'The email format is invalid.';
      default:
        return 'Unknown error occurred. Please check your credentials or try again later.';
    }
  }
  

  @override
  ResultVoid logout() async{
     try {
      await _auth.signOut();
      final authService = sl<AuthService>();
      await authService.clearAuthData();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure('Logout failed: $e'));
    }
  }
}
