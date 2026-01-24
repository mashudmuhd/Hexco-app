import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hexco_app/src/skills/data/models/winner_model.dart';
import 'package:hexco_app/src/skills/domain/entities/skill_user_entity.dart';
import 'package:hexco_app/src/skills/domain/entities/winner_entity.dart';

abstract class SkillsRemoteDataSource {
  Future<List<SkillUserEntity>> searchUsersBySkill(String skill);
  Future<List<WinnerEntity>> getWinners();
}

class SkillsRemoteDataSourceImpl implements SkillsRemoteDataSource {
  final FirebaseFirestore firestore;

  SkillsRemoteDataSourceImpl({required this.firestore});

  @override
  Future<List<SkillUserEntity>> searchUsersBySkill(String skill) async {
    try {
      if (skill.isEmpty) {
        return [];
      }

      // Convert search term to lowercase for case-insensitive search
      final searchTerm = skill.toLowerCase();

      // Get all users and filter for case-insensitive matches
      final querySnapshot = await firestore.collection('users').get();

      // Filter results to include case-insensitive matches
      final currentUser = FirebaseAuth.instance.currentUser;
      final allDocs = querySnapshot.docs.where((doc) {
        final data = doc.data();
        if (currentUser != null && data['uid'] == currentUser.uid) {
          return false;
        }
        final userSkill = (data['skill'] as String?)?.toLowerCase() ?? '';
        return userSkill.contains(searchTerm);
      }).toList();

      // Convert to entities
      final users = allDocs.map((doc) {
        final data = doc.data();
        return SkillUserEntity(
          userId: data['uid'] as String? ?? '',
          fullName: data['fullName'] as String? ?? 'Unknown',
          skill: data['skill'] as String? ?? '',
          email: data['email'] as String? ?? '',
          profileImage: data['profileImage'] as String?,
        );
      }).toList();

      return users;
    } catch (e) {
      throw Exception('Failed to search users: $e');
    }
  }

  @override
  Future<List<WinnerEntity>> getWinners() async {
    try {
      final querySnapshot =
          await firestore.collection('winners').orderBy('rank').limit(3).get();

      return querySnapshot.docs
          .map((doc) => WinnerModel.fromFirestore(doc.data(), doc.id))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch winners: $e');
    }
  }
}
