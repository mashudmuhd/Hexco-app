import 'package:dartz/dartz.dart';
import 'package:hexco_app/core/use_cases/use_case.dart';
import 'package:hexco_app/service_locator.dart';
import 'package:hexco_app/src/skills/domain/entities/skill_user_entity.dart';
import 'package:hexco_app/src/skills/domain/repository/skills_repository.dart';

class SearchUsersBySkillUseCase
    implements UseCase<Either<String, List<SkillUserEntity>>, String> {
  @override
  Future<Either<String, List<SkillUserEntity>>> call({String? params}) {
    return sl<SkillsRepository>().searchUsersBySkill(params ?? '');
  }
}
