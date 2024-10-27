import 'package:dartz/dartz.dart';
import 'package:hexco_app/core/configs/type_def.dart';
import 'package:hexco_app/core/use_cases/use_case.dart';
import 'package:hexco_app/service_locator.dart';
import 'package:hexco_app/src/auth/domain/respository/auth_repository.dart';

import '../../data/models/create_user_request.dart';

class SignUpUseCase implements UseCase<Either,CreateUserRequest> {
  @override
  ResultVoid call({CreateUserRequest? params}) {
    return sl<AuthRepository>().signUp(params!);
  }
  

}