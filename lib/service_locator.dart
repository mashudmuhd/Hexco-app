import 'package:get_it/get_it.dart';
import 'package:hexco_app/src/auth/data/repository/auth_repo_impl.dart';
import 'package:hexco_app/src/auth/data/sources/auth_firebase_service.dart';
import 'package:hexco_app/src/auth/domain/respository/auth_repository.dart';
import 'package:hexco_app/src/auth/domain/usecases/sigin_in.dart';
import 'package:hexco_app/src/auth/domain/usecases/sign_up.dart';

final sl = GetIt.instance;

Future<void>initializeDependencies()async{

  sl.registerSingleton<AuthFirebaseService>(AuthFirebaseServiceImp());
  
  sl.registerSingleton<AuthRepository>(AuthRepositoryImpl());

  sl.registerSingleton<SignUpUseCase>(SignUpUseCase());

  sl.registerSingleton<SignInUseCase>(SignInUseCase());


}
