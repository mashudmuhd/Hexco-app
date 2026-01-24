import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hexco_app/common/widgets/button/app_button.dart';
import 'package:hexco_app/common/widgets/social_icon_widget/social_icon_widget.dart';
import 'package:hexco_app/core/configs/style_manager/font_style.dart';
import 'package:hexco_app/service_locator.dart';
import 'package:hexco_app/common/widgets/loading/lottie_loading.dart';
import 'package:hexco_app/common/widgets/notifications/app_notifications.dart';
import 'package:hexco_app/src/auth/domain/use_case/signin_with_google_usecase.dart';
// Temporarily disabled - Facebook and X login
// import 'package:hexco_app/src/auth/domain/use_case/signin_with_facebook_usecase.dart';
// import 'package:hexco_app/src/auth/domain/use_case/signin_with_x_usecase.dart';

class GetStartedPage extends StatefulWidget {
  const GetStartedPage({super.key});

  @override
  State<GetStartedPage> createState() => _GetStartedPageState();
}

class _GetStartedPageState extends State<GetStartedPage> {
  bool _isLoading = false;

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isLoading = true);
    try {
      final result = await sl<SignInWithGoogleUseCase>().call();
      result.fold(
        (failure) {
          if (mounted) {
            AppNotifications.showPremiumSnackBar(
              context,
              failure.message,
              isError: true,
            );
          }
        },
        (_) {
          if (mounted) {
            context.go('/main');
          }
        },
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // Temporarily disabled - Facebook and X login handlers
  /*
  Future<void> _handleFacebookSignIn() async {
    setState(() => _isLoading = true);
    try {
      final result = await sl<SignInWithFacebookUseCase>().call();
      result.fold(
        (failure) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(failure.message)),
            );
          }
        },
        (_) {
          if (mounted) {
            context.go('/main');
          }
        },
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleXSignIn() async {
    setState(() => _isLoading = true);
    try {
      final result = await sl<SignInWithXUseCase>().call();
      result.fold(
        (failure) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(failure.message)),
            );
          }
        },
        (_) {
          if (mounted) {
            context.go('/main');
          }
        },
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
  */

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 52),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Get Started",
                    style: getCustomTitleText(),
                  ),
                  Text("Start with sign up or sign in",
                      style: getRegularTextStyle()),
                  const SizedBox(
                    height: 115,
                  ),
                  AppButton(
                      buttonText: "SIGN IN",
                      onPressed: () => context.push('/sign-in')),
                  AppButton(
                      buttonText: "SIGN UP",
                      onPressed: () => context.push('/sign-up')),
                  SocialIconsRow(
                    onGooglePressed: _isLoading ? null : _handleGoogleSignIn,
                    // Facebook and X login temporarily disabled
                    // onFacebookPressed: _isLoading ? null : _handleFacebookSignIn,
                    // onXPressed: _isLoading ? null : _handleXSignIn,
                  ),
                ],
              ),
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: const Center(
                child: const LottieLoading(),
              ),
            ),
        ],
      ),
    );
  }
}
