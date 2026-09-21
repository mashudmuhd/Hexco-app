import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloudinary/cloudinary.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:hexco_app/src/add_post/data/repository/post_repo_impl.dart';
import 'package:hexco_app/src/add_post/data/sources/remote_data_sources.dart';
import 'package:hexco_app/src/add_post/domain/repository/post_repository.dart';
import 'package:hexco_app/src/add_post/domain/use_case/create_post_usecase.dart';
import 'package:hexco_app/src/add_post/domain/use_case/get_approved_post_usecase.dart';
import 'package:hexco_app/src/add_post/domain/use_case/toggle_like_usecase.dart';
import 'package:hexco_app/src/add_post/domain/use_case/upload_post_usecase.dart';
import 'package:hexco_app/src/auth/data/repository/auth_repo_impl.dart';
import 'package:hexco_app/src/auth/data/sources/auth_firebase_service.dart';
import 'package:hexco_app/src/auth/domain/respository/auth_repository.dart';
import 'package:hexco_app/src/auth/domain/usecases/sigin_in.dart';
import 'package:hexco_app/src/auth/domain/usecases/sign_up.dart';
import 'package:hexco_app/src/auth/domain/usecases/reset_password_usecase.dart';
import 'package:hexco_app/src/auth/domain/usecases/delete_account_usecase.dart';
import 'package:hexco_app/src/chat/data/repository/messaging_repository_impl.dart';
import 'package:hexco_app/src/chat/data/sources/messaging_remote_data_source.dart';
import 'package:hexco_app/src/chat/domain/repository/messaging_repository.dart';
import 'package:hexco_app/src/chat/domain/usecases/get_message_usecase.dart';
import 'package:hexco_app/src/chat/domain/usecases/messaging_usecase.dart';
import 'package:hexco_app/src/chat/domain/usecases/get_conversation_usecase.dart';
import 'package:hexco_app/src/user_profile/data/repository/profile_repo_imp.dart';
import 'package:hexco_app/src/user_profile/data/sources/get_profile_data_source.dart';
import 'package:hexco_app/src/user_profile/domain/repository/profile_repository.dart';
import 'package:hexco_app/src/user_profile/domain/usecases/user_profile_usecase.dart';
import 'package:hexco_app/src/skills/data/repository/skills_repository_impl.dart';
import 'package:hexco_app/src/skills/data/sources/skills_remote_data_source.dart';
import 'package:hexco_app/src/skills/domain/repository/skills_repository.dart';
import 'package:hexco_app/src/skills/domain/usecases/get_winners_usecase.dart';
import 'package:hexco_app/src/skills/domain/usecases/search_users_by_skill_usecase.dart';
import 'package:hexco_app/src/user_profile/domain/usecases/update_profile_usecase.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hexco_app/src/notifications/notification_service.dart';
import 'package:hexco_app/src/auth/domain/use_case/signin_with_google_usecase.dart';
import 'package:hexco_app/src/auth/domain/use_case/signin_with_facebook_usecase.dart';
import 'package:hexco_app/src/auth/domain/use_case/signin_with_x_usecase.dart';

import 'package:hexco_app/src/add_post/domain/use_case/get_user_posts_usecase.dart';
import 'package:hexco_app/src/add_post/domain/use_case/delete_post_usecase.dart';
import 'package:hexco_app/src/add_post/domain/use_case/update_post_usecase.dart';

import 'package:hexco_app/src/comments/data/repository/comment_repository_impl.dart';
import 'package:hexco_app/src/comments/data/sources/comment_remote_data_source.dart';
import 'package:hexco_app/src/comments/domain/repository/comment_repository.dart';
import 'package:hexco_app/src/comments/domain/use_case/comment_usecases.dart';

import 'core/auth_service.dart';

final sl = GetIt.instance;

Future<void> initializeDependencies() async {
  // ... (previous external dependencies)
  // External dependencies
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(sharedPreferences);
  // Register AuthService
  sl.registerSingleton<AuthService>(AuthService(sl()));

  sl.registerSingleton<AuthFirebaseService>(AuthFirebaseServiceImp());

  sl.registerSingleton<AuthRepository>(AuthRepositoryImpl());
  sl.registerLazySingleton<ProfileRepository>(() => ProfileRepositoryImpl());
  sl.registerLazySingleton<GetProfileDataSource>(
      () => GetProfileDataSourceImp());
  sl.registerSingleton<SignUpUseCase>(SignUpUseCase());
  sl.registerSingleton<SignInUseCase>(SignInUseCase());
  sl.registerSingleton<UserProfileUseCase>(UserProfileUseCase());
  sl.registerSingleton<UpdateProfileUseCase>(UpdateProfileUseCase());
  sl.registerSingleton<ResetPasswordUseCase>(ResetPasswordUseCase());
  sl.registerSingleton<DeleteAccountUseCase>(DeleteAccountUseCase());
  sl.registerLazySingleton(() => SignInWithGoogleUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(
      () => SignInWithFacebookUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => SignInWithXUseCase(sl<AuthRepository>()));

  final cloudinary = Cloudinary.signedConfig(
    cloudName: 'dmyx1nj9r',
    apiKey: '754925518654252',
    apiSecret: 'vDvox88p6j1ZwrWh1Q0c4bvNP-U',
  );
  sl.registerSingleton<Cloudinary>(cloudinary);

  // Data Sources
  sl.registerLazySingleton<PostRemoteDataSource>(
    () => PostRemoteDataSourceImpl(
      firestore: FirebaseFirestore.instance,
      auth: FirebaseAuth.instance,
      cloudinary: sl<Cloudinary>(),
    ),
  );
  sl.registerLazySingleton<MessagingRemoteDataSource>(
    () => MessagingRemoteDataSourceImpl(
      firestore: FirebaseFirestore.instance,
      auth: FirebaseAuth.instance,
    ),
  );

  sl.registerLazySingleton<SkillsRemoteDataSource>(
    () => SkillsRemoteDataSourceImpl(
      firestore: FirebaseFirestore.instance,
    ),
  );

  sl.registerLazySingleton<CommentRemoteDataSource>(
    () => CommentRemoteDataSourceImpl(),
  );
  // Repositories
  sl.registerLazySingleton<PostRepository>(
    () => PostRepositoryImpl(sl<PostRemoteDataSource>()),
  );

  sl.registerLazySingleton<MessagingRepository>(
    () => MessagingRepositoryImpl(),
  );

  sl.registerLazySingleton<SkillsRepository>(
    () => SkillsRepositoryImpl(remoteDataSource: sl<SkillsRemoteDataSource>()),
  );

  sl.registerLazySingleton<CommentRepository>(
    () =>
        CommentRepositoryImpl(remoteDataSource: sl<CommentRemoteDataSource>()),
  );

// Use Cases
  sl.registerLazySingleton(() => GetApprovedPostsUseCase(sl<PostRepository>()));
  sl.registerLazySingleton(() => GetUserPostsUseCase(sl<PostRepository>()));
  sl.registerLazySingleton(() => UploadMediaUseCase(sl<PostRepository>()));
  sl.registerLazySingleton(() => CreatePostUseCase(sl<PostRepository>()));
  sl.registerLazySingleton(() => ToggleLikeUseCase(sl<PostRepository>()));
  sl.registerLazySingleton(() => DeletePostUseCase(sl<PostRepository>()));
  sl.registerLazySingleton(() => UpdatePostUseCase(sl<PostRepository>()));
  sl.registerLazySingleton(() => SendMessageUseCase());
  sl.registerLazySingleton(() => GetMessagesUseCase());
  sl.registerLazySingleton(() => SearchUsersBySkillUseCase());
  sl.registerLazySingleton(
      () => GetWinnersUseCase(repository: sl<SkillsRepository>()));

  sl.registerLazySingleton(() => AddCommentUseCase(sl<CommentRepository>()));
  sl.registerLazySingleton(() => GetCommentsUseCase(sl<CommentRepository>()));

  sl.registerLazySingleton(
      () => GetConversationsUseCase(sl<MessagingRepository>()));

  // Notification Service
  sl.registerSingleton<NotificationService>(NotificationService());
}
