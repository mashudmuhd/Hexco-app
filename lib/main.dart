import 'package:flutter/material.dart';
import 'package:hexco_app/core/app_router/app_router.dart';
import 'package:hexco_app/core/configs/theme/app_theme.dart';
import 'package:hexco_app/src/onborading/presentation/pages/sign_in/signin.dart';
import 'package:hexco_app/src/onborading/presentation/pages/sign_up/sign_up.dart';
import 'package:hexco_app/src/onborading/presentation/pages/splash/splash.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
     final AppRouter appRouter = AppRouter();
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: AppTheme.lightTheme,
      routerConfig: appRouter.router,
      
    );
  }
}