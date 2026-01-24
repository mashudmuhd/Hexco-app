import 'package:dartz/dartz.dart';
import 'package:hexco_app/core/use_cases/use_case.dart';
import 'package:hexco_app/src/skills/domain/entities/winner_entity.dart';
import 'package:hexco_app/src/skills/domain/repository/skills_repository.dart';

class GetWinnersUseCase
    implements UseCase<Either<String, List<WinnerEntity>>, NoParams> {
  final SkillsRepository repository;

  GetWinnersUseCase({required this.repository});

  @override
  Future<Either<String, List<WinnerEntity>>> call({NoParams? params}) async {
    return await repository.getWinners();
  }
}

class NoParams {
  const NoParams();
}
