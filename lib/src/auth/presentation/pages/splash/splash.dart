import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:hexco_app/core/configs/assets/app_images.dart';
import 'package:hexco_app/core/auth_service.dart';
import 'package:hexco_app/core/configs/theme/app_colors.dart';
import 'package:hexco_app/service_locator.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    redirect();
  }

  Future<void> redirect() async {
    await Future.delayed(const Duration(milliseconds: 2000));
    if (mounted) {
      final isLoggedIn = sl<AuthService>().isLoggedIn();
      if (isLoggedIn) {
        context.go('/main-page');
      } else {
        context.go('/get-started');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: Center(
          child: SvgPicture.asset(
            AppImages.hexcoAppLogo,
            width: 150,
            height: 150,
          ),
        ),
      ),
    );
  }
}
