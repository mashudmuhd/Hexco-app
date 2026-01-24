import 'package:dartz/dartz.dart';
import 'package:hexco_app/src/skills/domain/entities/skill_user_entity.dart';
import 'package:hexco_app/src/skills/domain/entities/winner_entity.dart';

abstract class SkillsRepository {
  Future<Either<String, List<SkillUserEntity>>> searchUsersBySkill(
      String skill);
  Future<Either<String, List<WinnerEntity>>> getWinners();
}
