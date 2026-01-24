import 'package:dartz/dartz.dart';
import 'package:hexco_app/common/failure.dart';
import 'package:hexco_app/core/use_cases/use_case.dart';
import 'package:hexco_app/src/auth/domain/respository/auth_repository.dart';

class SignInWithXUseCase implements UseCase<Either<Failure, void>, NoParams> {
  final AuthRepository repository;

  SignInWithXUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call({NoParams? params}) async {
    return await repository.signInWithX();
  }
}

class NoParams {
  const NoParams();
}
