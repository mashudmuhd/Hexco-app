import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hexco_app/src/auth/presentation/bottom_nav/main_page.dart';
import 'package:hexco_app/src/auth/presentation/bottom_nav/pages/home/home.dart';
import 'package:hexco_app/src/auth/presentation/pages/get_started/get_started.dart';
import 'package:hexco_app/src/auth/presentation/pages/sign_in/signin.dart';
import 'package:hexco_app/src/auth/presentation/pages/sign_up/sign_up.dart';
import 'package:hexco_app/src/auth/presentation/pages/splash/splash.dart';

class AppRouter {
  final GoRouter _router;

  AppRouter() : _router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) =>const  SplashPage(),
      ),
      GoRoute(
        path: '/get-started',
        name: 'getStarted',
        builder: (context, state) => const GetStartedPage(),
      ),
      GoRoute(
        path: '/sign-in',
        name: 'signIn',
        builder: (context, state) =>  SiginPage(),
      ),
      GoRoute(
        path: '/sign-up',
        name: 'signUp',
        builder: (context, state) =>  SignUpPage(),
      ),

      GoRoute(
        path: '/home-page',
        name: 'home',
        builder: (context, state) => const HomePage(),
      ),

       GoRoute(
        path: '/main-page',
        name: 'main',
        builder: (context, state) =>  MainPage(),
      ),
    ],
    redirect: (context, state) {
      return null; 
    },
  );

  GoRouter get router => _router;
}
