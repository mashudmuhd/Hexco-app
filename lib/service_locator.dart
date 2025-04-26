import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:hexco_app/src/auth/data/repository/auth_repo_impl.dart';
import 'package:hexco_app/src/auth/data/sources/auth_firebase_service.dart';
import 'package:hexco_app/src/auth/domain/respository/auth_repository.dart';
import 'package:hexco_app/src/auth/domain/usecases/sigin_in.dart';
import 'package:hexco_app/src/auth/domain/usecases/sign_up.dart';
import 'package:hexco_app/src/user_profile/data/repository/profile_repo_imp.dart';
import 'package:hexco_app/src/user_profile/data/sources/get_profile_data_source.dart';
import 'package:hexco_app/src/user_profile/domain/repository/profile_repository.dart';
import 'package:hexco_app/src/user_profile/domain/usecases/user_profile_usecase.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/auth_service.dart';

final sl = GetIt.instance;

Future<void>initializeDependencies()async{

  // External dependencies
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(sharedPreferences);
  // Register AuthService
  sl.registerSingleton<AuthService>(AuthService(sl()));

  sl.registerSingleton<AuthFirebaseService>(AuthFirebaseServiceImp());
  
  sl.registerSingleton<AuthRepository>(AuthRepositoryImpl());
  sl.registerLazySingleton<ProfileRepository>(() => ProfileRepositoryImpl());
  sl.registerLazySingleton<GetProfileDataSource>(() => GetProfileDataSourceImp());
  sl.registerSingleton<SignUpUseCase>(SignUpUseCase());
  sl.registerSingleton<SignInUseCase>(SignInUseCase());
  sl.registerSingleton<UserProfileUseCase>(UserProfileUseCase());
}
