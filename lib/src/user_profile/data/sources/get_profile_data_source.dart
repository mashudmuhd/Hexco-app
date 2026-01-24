import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:hexco_app/core/configs/type_def.dart';

import '../../../../common/failure.dart';
import '../models/profile_model.dart';

abstract class GetProfileDataSource {
  ResultFuture<ProfileModel> getUser(String userID);
  ResultVoid updateProfile(ProfileModel profile);
}

class GetProfileDataSourceImp implements GetProfileDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  ResultFuture<ProfileModel> getUser(String userID) async {
    try {
      // Get user document from Firestore
      final docSnapshot =
          await _firestore.collection('users').doc(userID).get();
      if (!docSnapshot.exists) {
        return const Left(ServerFailure('User not found'));
      }
      // Convert document data to ProfileModel
      final profile = ProfileModel.fromFirestore(
        docSnapshot.data() as Map<String, dynamic>,
        docSnapshot.id,
      );
      return Right(profile);
    } on FirebaseException catch (e) {
      final message = _handleFirestoreError(e);
      return Left(ServerFailure(message));
    } catch (e) {
      return const Left(ServerFailure('Failed to fetch user profile'));
    }
  }

  @override
  ResultVoid updateProfile(ProfileModel profile) async {
    try {
      await _firestore
          .collection('users')
          .doc(profile.uid)
          .update(profile.toMap());
      return const Right(null);
    } on FirebaseException catch (e) {
      final message = _handleFirestoreError(e);
      return Left(ServerFailure(message));
    } catch (e) {
      return const Left(ServerFailure('Failed to update user profile'));
    }
  }

  String _handleFirestoreError(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return 'You don\'t have permission to access this data';
      case 'not-found':
        return 'Requested document was not found';
      case 'unavailable':
        return 'Service is unavailable. Please try again later';
      default:
        return 'Failed to fetch user data: ${e.message}';
    }
  }
}
