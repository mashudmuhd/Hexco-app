import 'package:dartz/dartz.dart';
import 'package:hexco_app/common/failure.dart';
import 'package:hexco_app/core/configs/type_def.dart';
import 'package:hexco_app/core/use_cases/use_case.dart';
import 'package:hexco_app/service_locator.dart';
import 'package:hexco_app/src/auth/domain/respository/auth_repository.dart';

class ResetPasswordUseCase implements UseCase<Either<Failure, void>, String> {
  @override
  ResultVoid call({String? params}) {
    return sl<AuthRepository>().resetPassword(params!);
  }
}
