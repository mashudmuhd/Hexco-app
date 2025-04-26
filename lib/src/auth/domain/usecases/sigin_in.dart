import 'package:dartz/dartz.dart';
import 'package:hexco_app/core/use_cases/use_case.dart';
import 'package:hexco_app/src/auth/data/models/create_user_request.dart';

import '../../../../service_locator.dart';
import '../respository/auth_repository.dart';

class SignInUseCase implements UseCase<Either,SiginInRequest>{
  @override
  Future<Either> call({SiginInRequest? params})async {
    return await sl<AuthRepository>().signIn(params!);
  }
  
}