import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hexco_app/src/auth/presentation/bottom_nav/main_page.dart';
import 'package:hexco_app/src/auth/presentation/bottom_nav/pages/home/home.dart';
import 'package:hexco_app/src/auth/presentation/pages/get_started/get_started.dart';
import 'package:hexco_app/src/auth/presentation/pages/sign_in/signin.dart';
import 'package:hexco_app/src/auth/presentation/pages/sign_up/sign_up.dart';
import 'package:hexco_app/src/auth/presentation/pages/splash/splash.dart';
import 'package:hexco_app/src/chat/presentation/pages/message/chat_page.dart';
import 'package:hexco_app/src/user_profile/presentation/pages/user_profile_page.dart';
import '../../src/skills/domain/entities/skill_user_entity.dart';
import '../../service_locator.dart';
import '../auth_service.dart';

class AppRouter {
  final GoRouter _router;

  AppRouter()
      : _router = GoRouter(
          initialLocation: '/splash',
          routes: [
            GoRoute(
              path: '/splash',
              name: 'splash',
              builder: (context, state) => const SplashPage(),
            ),
            GoRoute(
              path: '/get-started',
              name: 'getStarted',
              builder: (context, state) => const GetStartedPage(),
            ),
            GoRoute(
              path: '/sign-in',
              name: 'signIn',
              builder: (context, state) => SiginPage(),
            ),
            GoRoute(
              path: '/sign-up',
              name: 'signUp',
              builder: (context, state) => SignUpPage(),
            ),
            GoRoute(
              path: '/home-page',
              name: 'home',
              builder: (context, state) => const HomePage(),
            ),
            GoRoute(
              path: '/main-page',
              name: 'main',
              builder: (context, state) => const MainPage(),
            ),
            GoRoute(
              path: '/user-profile/:userId',
              name: 'userProfile',
              builder: (context, state) {
                final user = state.extra as SkillUserEntity?;
                final userId = state.pathParameters['userId']!;
                // Fallback if user is not passed (should handle fetching in page if strictly required)
                final effectiveUser = user ??
                    SkillUserEntity(
                      userId: userId,
                      fullName: 'User',
                      skill: '',
                      email: '',
                      // Add defaults or logic to fetch if needed
                    );
                return UserProfilePage(user: effectiveUser);
              },
            ),
            GoRoute(
              path: '/chat-screen',
              name: 'chat',
              builder: (context, state) => ChatScreen(),
            ),
          ],
          redirect: (BuildContext context, GoRouterState state) {
            final authService = sl<AuthService>();
            final isLoggedIn = authService.isLoggedIn();
            final isSplash = state.matchedLocation == '/splash';
            final isAuthRoute = state.matchedLocation == '/sign-in' ||
                state.matchedLocation == '/sign-up' ||
                state.matchedLocation == '/get-started';
            // If we're on the splash screen, decide where to go next
            if (isSplash) {
              return isLoggedIn ? '/main-page' : '/get-started';
            }
            // If user is not logged in and trying to access protected routes
            if (!isLoggedIn && !isAuthRoute && !isSplash) {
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
