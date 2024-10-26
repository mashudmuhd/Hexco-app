import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hexco_app/src/onborading/presentation/pages/get_started/get_started.dart';
import 'package:hexco_app/src/onborading/presentation/pages/sign_in/signin.dart';
import 'package:hexco_app/src/onborading/presentation/pages/sign_up/sign_up.dart';
import 'package:hexco_app/src/onborading/presentation/pages/splash/splash.dart';

class AppRouter {
  final GoRouter _router;

  AppRouter() : _router = GoRouter(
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
        builder: (context, state) => const SiginPage(),
      ),
      GoRoute(
        path: '/sign-up',
        name: 'signUp',
        builder: (context, state) => const SignUpPage(),
      ),
    ],
    redirect: (context, state) {
      return null; 
    },
  );

  GoRouter get router => _router;
}
