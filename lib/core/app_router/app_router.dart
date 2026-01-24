import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hexco_app/src/auth/presentation/bottom_nav/main_page.dart';
import 'package:hexco_app/src/auth/presentation/bottom_nav/pages/home/home.dart';
import 'package:hexco_app/src/auth/presentation/pages/get_started/get_started.dart';
import 'package:hexco_app/src/auth/presentation/pages/sign_in/signin.dart';
import 'package:hexco_app/src/auth/presentation/pages/sign_up/sign_up.dart';
import 'package:hexco_app/src/chat/presentation/pages/message/chat_page.dart';
import 'package:hexco_app/src/user_profile/data/models/profile_model.dart';
import 'package:hexco_app/src/user_profile/presentation/pages/edit_profile.dart';
import 'package:hexco_app/src/user_profile/presentation/pages/user_profile_page.dart';
import '../../src/skills/domain/entities/skill_user_entity.dart';
import '../../service_locator.dart';
import '../auth_service.dart';

class AppRouter {
  final GoRouter _router;

  AppRouter()
      : _router = GoRouter(
          initialLocation: '/main-page',
          routes: [
            GoRoute(
              path: '/get-started',
              name: 'getStarted',
              pageBuilder: (context, state) => CustomTransitionPage(
                key: state.pageKey,
                child: const GetStartedPage(),
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
              ),
            ),
            GoRoute(
              path: '/sign-in',
              name: 'signIn',
              pageBuilder: (context, state) => CustomTransitionPage(
                key: state.pageKey,
                child: SiginPage(),
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
              ),
            ),
            GoRoute(
              path: '/sign-up',
              name: 'signUp',
              pageBuilder: (context, state) => CustomTransitionPage(
                key: state.pageKey,
                child: SignUpPage(),
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
              ),
            ),
            GoRoute(
              path: '/home-page',
              name: 'home',
              pageBuilder: (context, state) => CustomTransitionPage(
                key: state.pageKey,
                child: const HomePage(),
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
              ),
            ),
            GoRoute(
              path: '/main-page',
              name: 'main',
              pageBuilder: (context, state) => CustomTransitionPage(
                key: state.pageKey,
                child: const MainPage(),
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
              ),
            ),
            GoRoute(
              path: '/user-profile/:userId/:userName',
              name: 'userProfile',
              pageBuilder: (context, state) {
                final SkillUserEntity? passedUser =
                    state.extra is SkillUserEntity
                        ? state.extra as SkillUserEntity
                        : null;
                final String userId = state.pathParameters['userId']!;
                final String userName =
                    Uri.decodeComponent(state.pathParameters['userName']!);
                final SkillUserEntity effectiveUser = passedUser ??
                    SkillUserEntity(
                      userId: userId,
                      fullName: userName,
                      skill: '',
                      email: '',
                    );
                return CustomTransitionPage(
                  key: state.pageKey,
                  child: UserProfilePage(user: effectiveUser),
                  transitionsBuilder:
                      (context, animation, secondaryAnimation, child) {
                    return FadeTransition(opacity: animation, child: child);
                  },
                );
              },
            ),
            GoRoute(
              path: '/chat-screen',
              name: 'chat',
              pageBuilder: (context, state) => CustomTransitionPage(
                key: state.pageKey,
                child: ChatScreen(),
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
              ),
            ),
            GoRoute(
              path: '/edit-profile',
              name: 'editProfile',
              pageBuilder: (context, state) {
                final profile = state.extra as ProfileModel;
                return CustomTransitionPage(
                  key: state.pageKey,
                  child: EditProfilePage(profile: profile),
                  transitionsBuilder:
                      (context, animation, secondaryAnimation, child) {
                    return SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 1),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    );
                  },
                );
              },
            ),
          ],
          redirect: (BuildContext context, GoRouterState state) {
            final authService = sl<AuthService>();
            final isLoggedIn = authService.isLoggedIn();
            final isAuthRoute = state.matchedLocation == '/sign-in' ||
                state.matchedLocation == '/sign-up' ||
                state.matchedLocation == '/get-started';

            // If user is not logged in and trying to access protected routes
            if (!isLoggedIn && !isAuthRoute) {
              return '/get-started';
            }
            // If user is logged in and trying to access auth routes
            if (isLoggedIn && isAuthRoute) {
              return '/main-page';
            }
            // No redirect needed
            return null;
          },
        );

  GoRouter get router => _router;
}
