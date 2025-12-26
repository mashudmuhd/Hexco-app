import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hexco_app/core/app_router/app_router.dart';
import 'package:hexco_app/core/configs/theme/app_theme.dart';
import 'package:hexco_app/firebase_options.dart';
import 'package:hexco_app/service_locator.dart';
import 'package:hexco_app/src/notifications/notification_service.dart';
import 'package:hexco_app/src/add_post/domain/use_case/create_post_usecase.dart';
import 'package:hexco_app/src/add_post/domain/use_case/get_approved_post_usecase.dart';
import 'package:hexco_app/src/add_post/domain/use_case/toggle_like_usecase.dart';
import 'package:hexco_app/src/add_post/domain/use_case/upload_post_usecase.dart';
import 'package:hexco_app/src/add_post/presentation/post_bloc.dart';
import 'package:hexco_app/src/chat/domain/usecases/get_message_usecase.dart';
import 'package:hexco_app/src/chat/domain/usecases/messaging_usecase.dart';
import 'package:hexco_app/src/chat/domain/usecases/get_conversation_usecase.dart';
import 'package:hexco_app/src/chat/presentation/bloc/messaging_bloc_bloc.dart';
import 'package:hexco_app/src/skills/domain/usecases/search_users_by_skill_usecase.dart';
import 'package:hexco_app/src/skills/presentation/bloc/search_bloc.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';

Future<void> main() async {
  print('🚀 Starting app initialization...');
  WidgetsFlutterBinding.ensureInitialized();
  print('✅ WidgetsFlutterBinding initialized');

  HydratedBloc.storage = await HydratedStorage.build(
    storageDirectory: kIsWeb
        ? HydratedStorage.webStorageDirectory
        : await getApplicationDocumentsDirectory(),
  );
  print('✅ HydratedStorage initialized');

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  print('✅ Firebase initialized');

  await initializeDependencies();
  print('✅ Dependencies initialized');

  // Initialize Notifications
  await sl<NotificationService>().initialize();
  print('✅ NotificationService initialized');

  await dotenv.load(fileName: ".env");
  print('✅ Dotenv loaded');

  runApp(const MyApp());
  print('✅ App started');
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    final AppRouter appRouter = AppRouter();
    return MultiBlocProvider(
        providers: [
          BlocProvider<PostBloc>(
            create: (context) => PostBloc(
              getPosts: sl<GetApprovedPostsUseCase>(),
              uploadMedia: sl<UploadMediaUseCase>(),
              createPost: sl<CreatePostUseCase>(),
              toggleLike: sl<ToggleLikeUseCase>(),
            ),
          ),
          BlocProvider<MessagingBloc>(
              create: (context) => MessagingBloc(
                    getMessages: sl<GetMessagesUseCase>(),
                    sendMessage: sl<SendMessageUseCase>(),
                    getConversations: sl<GetConversationsUseCase>(),
                  )),
          BlocProvider<SearchBloc>(
            create: (context) => SearchBloc(
              searchUsersBySkill: sl<SearchUsersBySkillUseCase>(),
            ),
          ),
          // Add other bloc providers if needed
        ],
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: 'Flutter Demo',
          theme: AppTheme.lightTheme,
          routerConfig: appRouter.router,
        ));
  }
}
