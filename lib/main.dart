import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hexco_app/core/app_router/app_router.dart';
import 'package:hexco_app/core/configs/theme/app_theme.dart';
import 'package:hexco_app/firebase_options.dart';
import 'package:hexco_app/service_locator.dart';
import 'package:hexco_app/src/user_profile/presentation/bloc/profile_cubit.dart';
import 'package:hexco_app/src/notifications/notification_service.dart';
import 'package:hexco_app/src/add_post/domain/use_case/create_post_usecase.dart';
import 'package:hexco_app/src/add_post/domain/use_case/get_approved_post_usecase.dart';
import 'package:hexco_app/src/add_post/domain/use_case/toggle_like_usecase.dart';
import 'package:hexco_app/src/add_post/domain/use_case/upload_post_usecase.dart';
import 'package:hexco_app/src/add_post/presentation/post_bloc.dart';
import 'package:hexco_app/src/add_post/domain/use_case/delete_post_usecase.dart';
import 'package:hexco_app/src/add_post/domain/use_case/update_post_usecase.dart';
import 'package:hexco_app/src/chat/domain/usecases/get_message_usecase.dart';
import 'package:hexco_app/src/chat/domain/usecases/messaging_usecase.dart';
import 'package:hexco_app/src/chat/domain/usecases/get_conversation_usecase.dart';
import 'package:hexco_app/src/chat/presentation/bloc/messaging_bloc_bloc.dart';
import 'package:hexco_app/src/skills/domain/usecases/get_winners_usecase.dart';
import 'package:hexco_app/src/skills/domain/usecases/search_users_by_skill_usecase.dart';
import 'package:hexco_app/src/skills/presentation/bloc/search_bloc.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';

import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:hexco_app/common/bloc/connectivity/connectivity_bloc.dart';
import 'package:hexco_app/common/widgets/error/no_connectivity_screen.dart';
import 'package:hexco_app/common/widgets/error/modern_error_screen.dart';
import 'package:hexco_app/common/widgets/error/global_crash_screen.dart';

Future<void> main() async {
  print('🚀 Starting app initialization...');

  // Set up global error handling
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return GlobalCrashScreen(details: details);
  };

  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    // You could add crash reporting service here (like Firebase Crashlytics)
    debugPrint('Crashlytics: ${details.exception}');
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Async Error: $error');
    return true;
  };

  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  print('✅ WidgetsFlutterBinding initialized and splash preserved');

  try {
    HydratedBloc.storage = await HydratedStorage.build(
      storageDirectory: kIsWeb
          ? HydratedStorage.webStorageDirectory
          : await getApplicationDocumentsDirectory(),
    );
    print('✅ HydratedStorage initialized');

    await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform);
    print('✅ Firebase initialized');

    await initializeDependencies();
    print('✅ Dependencies initialized');

    // Initialize Notifications
    await sl<NotificationService>().initialize();
    print('✅ NotificationService initialized');

    await dotenv.load(fileName: ".env");
    print('✅ Dotenv loaded');
  } catch (e) {
    print('❌ Error during initialization: $e');
  }

  runApp(const MyApp());
  print('✅ App started');

  // Remove splash screen after first frame
  FlutterNativeSplash.remove();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    final AppRouter appRouter = AppRouter();
    return MultiBlocProvider(
        providers: [
          BlocProvider<ConnectivityBloc>(
            create: (context) => ConnectivityBloc(),
          ),
          BlocProvider<PostBloc>(
            create: (context) => PostBloc(
              getPosts: sl<GetApprovedPostsUseCase>(),
              uploadMedia: sl<UploadMediaUseCase>(),
              createPost: sl<CreatePostUseCase>(),
              toggleLike: sl<ToggleLikeUseCase>(),
              deletePost: sl<DeletePostUseCase>(),
              updatePost: sl<UpdatePostUseCase>(),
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
              getWinnersUseCase: sl<GetWinnersUseCase>(),
            ),
          ),
          BlocProvider<ProfileCubit>(
            create: (context) => ProfileCubit(),
          ),
        ],
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: 'Hexco',
          theme: AppTheme.lightTheme,
          routerConfig: appRouter.router,
          builder: (context, child) {
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle.light,
              child: Stack(
                children: [
                  if (child != null) child,
                  BlocBuilder<ConnectivityBloc, ConnectivityState>(
                    builder: (context, state) {
                      Widget errorScreen =
                          const SizedBox.shrink(key: ValueKey('has_conn'));

                      if (state.status == ConnectivityStatus.disconnected) {
                        if (state.hasConnected) {
                          errorScreen = ModernErrorScreen(
                            key: const ValueKey('modern_error'),
                            title: 'Connection',
                            isOffline: true,
                            subtitle:
                                'You lost your internet connection. We\'ll bring you back as soon as you\'re online.',
                            icon: Icons.wifi_off_rounded,
                            onRetry: () {
                              // The bloc will automatically retry via its stream
                            },
                          );
                        } else {
                          errorScreen = const NoConnectivityScreen(
                              key: ValueKey('no_conn'));
                        }
                      }

                      return AnimatedSwitcher(
                        duration: const Duration(milliseconds: 500),
                        child: errorScreen,
                      );
                    },
                  ),
                ],
              ),
            );
          },
        ));
  }
}
