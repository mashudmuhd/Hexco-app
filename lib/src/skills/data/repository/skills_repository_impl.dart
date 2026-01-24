import 'package:dartz/dartz.dart';
import 'package:hexco_app/src/skills/data/sources/skills_remote_data_source.dart';
import 'package:hexco_app/src/skills/domain/entities/skill_user_entity.dart';
import 'package:hexco_app/src/skills/domain/entities/winner_entity.dart';
import 'package:hexco_app/src/skills/domain/repository/skills_repository.dart';

class SkillsRepositoryImpl implements SkillsRepository {
  final SkillsRemoteDataSource remoteDataSource;

  SkillsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<String, List<SkillUserEntity>>> searchUsersBySkill(
      String skill) async {
    try {
      final users = await remoteDataSource.searchUsersBySkill(skill);
      return Right(users);
    } catch (e) {
      return Left('Failed to search users: ${e.toString()}');
    }
  }

  @override
  Future<Either<String, List<WinnerEntity>>> getWinners() async {
    try {
      final winners = await remoteDataSource.getWinners();
      return Right(winners);
    } catch (e) {
      return Left('Failed to fetch winners: ${e.toString()}');
    }
  }
}
