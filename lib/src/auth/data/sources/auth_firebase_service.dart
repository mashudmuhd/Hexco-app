import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloudinary/cloudinary.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:hexco_app/common/failure.dart';
import 'package:hexco_app/core/configs/type_def.dart';
import 'package:hexco_app/service_locator.dart';
import 'package:hexco_app/src/auth/data/models/create_user_request.dart';
import 'package:logger/logger.dart';

import '../../../../core/auth_service.dart';

abstract class AuthFirebaseService {
  ResultVoid signUp(CreateUserRequest createUserRequest);
  ResultVoid signIn(SiginInRequest siginInRequest);
  ResultVoid signInWithGoogle();
  ResultVoid signInWithFacebook();
  ResultVoid signInWithX();
  ResultVoid logout();
  ResultVoid sendPasswordResetEmail(String email);
  ResultVoid deleteAccount();
}

class AuthFirebaseServiceImp extends AuthFirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  @override
  ResultVoid signIn(SiginInRequest siginInRequest) async {
    try {
      //signim email and password
      final userCredential =
          await FirebaseAuth.instance.signInWithEmailAndPassword(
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

      String? imageUrl;
      if (createUserRequest.profileImage != null) {
        try {
          final cloudinary = sl<Cloudinary>();
          final response = await cloudinary.upload(
            file: createUserRequest.profileImage!,
            resourceType: CloudinaryResourceType.image,
            folder: 'profiles/$uid',
          );
          imageUrl = response.secureUrl;
        } catch (e) {
          Logger().e('Profile image upload failed during sign up: $e');
          // We might want to continue even if image upload fails,
          // but for now let's just proceed with null image
        }
      }

      // 3. Prepare user data for Firestore
      final userData = {
        'uid': uid,
        'fullName': createUserRequest.fullName,
        'email': createUserRequest.email,
        'skill': createUserRequest.skill,
        'profileImage': imageUrl,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      //  Create user document in Firestore
      await _firestore.collection('users').doc(uid).set(userData);

      // Save user ID and login status after successful signup
      final authService = sl<AuthService>();
      await authService.setUserId(uid);
      await authService.setLoggedIn(true);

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
        return 'Incorrect email or password. Please try again.';
      case 'wrong-password':
        return 'Incorrect password, please re-enter it.';
      case 'user-not-found':
        return 'No user found with this email. Please sign up.';
      case 'email-already-in-use':
        return 'The email address is already in use by another account.';
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'invalid-email':
        return 'The email format is invalid.';
      default:
        return e.message ?? 'Unknown error occurred.';
    }
  }

  @override
  ResultVoid logout() async {
    try {
      // Remove FCM token before logging out
      final currentUser = _auth.currentUser;
      if (currentUser != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser.uid)
            .update({
          'fcmToken': FieldValue.delete(),
        });
      }

      await _auth.signOut();
      final authService = sl<AuthService>();
      await authService.clearAuthData();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure('Logout failed: $e'));
    }
  }

  @override
  ResultVoid sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return const Right(null);
    } on FirebaseAuthException catch (e) {
      return Left(ServerFailure(e.message ?? 'Failed to send reset email'));
    } catch (e) {
      return Left(ServerFailure('An error occurred: $e'));
    }
  }

  @override
  ResultVoid deleteAccount() async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        return Left(ServerFailure('No authenticated user found.'));
      }

      final String uid = currentUser.uid;

      // 1. Delete user posts from Firestore
      try {
        final postsSnapshot = await _firestore
            .collection('posts')
            .where('userId', isEqualTo: uid)
            .get();
        final batch = _firestore.batch();
        for (final doc in postsSnapshot.docs) {
          batch.delete(doc.reference);
        }
        await batch.commit();
      } catch (e) {
        Logger().w('Error cleaning up user posts during deletion: $e');
      }

      // 2. Delete user profile document from Firestore
      try {
        await _firestore.collection('users').doc(uid).delete();
      } catch (e) {
        Logger().w('Error deleting user profile doc from Firestore: $e');
      }

      // 3. Delete Firebase Auth user
      await currentUser.delete();

      // 4. Clear local session & cached authentication data
      final authService = sl<AuthService>();
      await authService.clearAuthData();

      return const Right(null);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        return Left(ServerFailure(
            'For security purposes, this operation requires a recent sign-in. Please log out, sign in again, and retry deleting your account.'));
      }
      String message = _handleFirebaseAuthError(e);
      Logger().w(message);
      return Left(ServerFailure(message));
    } catch (e) {
      Logger().e('Account deletion error: $e');
      return Left(ServerFailure('Failed to delete account: $e'));
    }
  }

  @override
  ResultVoid signInWithGoogle() async {
    try {
      // Trigger the Google Sign-In flow
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

      if (googleUser == null) {
        // User canceled the sign-in
        return Left(ServerFailure('Google sign-in was canceled'));
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the Google credential
      final userCredential = await _auth.signInWithCredential(credential);

      // Save user data to Firestore if new user
      await _saveUserToFirestore(userCredential.user!);

      // Save user ID and login status
      final authService = sl<AuthService>();
      await authService.setUserId(userCredential.user!.uid);
      await authService.setLoggedIn(true);

      return const Right(null);
    } on FirebaseAuthException catch (e) {
      String message = _handleFirebaseAuthError(e);
      Logger().w(message);
      return Left(ServerFailure(message));
    } catch (e) {
      Logger().e('Google sign-in error: $e');
      return Left(ServerFailure('Google sign-in failed: $e'));
    }
  }

  @override
  ResultVoid signInWithFacebook() async {
    try {
      // Trigger the Facebook Sign-In flow
      final LoginResult result = await FacebookAuth.instance.login();

      if (result.status != LoginStatus.success) {
        return Left(ServerFailure('Facebook sign-in was canceled or failed'));
      }

      // Create a credential from the access token
      final OAuthCredential facebookAuthCredential =
          FacebookAuthProvider.credential(result.accessToken!.tokenString);

      // Sign in to Firebase with the Facebook credential
      final userCredential =
          await _auth.signInWithCredential(facebookAuthCredential);

      // Save user data to Firestore if new user
      await _saveUserToFirestore(userCredential.user!);

      // Save user ID and login status
      final authService = sl<AuthService>();
      await authService.setUserId(userCredential.user!.uid);
      await authService.setLoggedIn(true);

      return const Right(null);
    } on FirebaseAuthException catch (e) {
      String message = _handleFirebaseAuthError(e);
      Logger().w(message);
      return Left(ServerFailure(message));
    } catch (e) {
      Logger().e('Facebook sign-in error: $e');
      return Left(ServerFailure('Facebook sign-in failed: $e'));
    }
  }

  @override
  ResultVoid signInWithX() async {
    // TODO: X (Twitter) login is currently disabled due to package compatibility issues
    // The twitter_login package is not compatible with the current Android Gradle Plugin
    // Alternative: Implement using firebase_auth's TwitterAuthProvider directly
    // or wait for package update
    return Left(ServerFailure(
        'X (Twitter) sign-in is currently unavailable. Please use Google or Facebook login.'));
  }

  // Helper method to save user data to Firestore
  Future<void> _saveUserToFirestore(User user) async {
    final userDoc = await _firestore.collection('users').doc(user.uid).get();

    // Only create a new document if the user doesn't exist
    if (!userDoc.exists) {
      final userData = {
        'uid': user.uid,
        'fullName': user.displayName ?? 'User',
        'email': user.email ?? '',
        'skill': '', // Can be updated later by the user
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await _firestore.collection('users').doc(user.uid).set(userData);
    }
  }
}
