import 'package:flutter/material.dart';
import 'package:hexco_app/core/configs/theme/app_colors.dart';

class GlobalCrashScreen extends StatelessWidget {
  final FlutterErrorDetails? details;

  const GlobalCrashScreen({
    super.key,
    this.details,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.greadientBgTop,
              AppColors.greadientBgBottom,
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.report_problem_rounded,
                size: 40,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 40),
            const Text(
              "Something",
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.w300,
              ),
            ),
            const Text(
              "Went Wrong",
              style: TextStyle(
                color: Colors.white,
                fontSize: 48,
                fontWeight: FontWeight.bold,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              "An unexpected error occurred. We've been notified and are working on a fix. Please try restarting the app.",
              style: TextStyle(
                color: Colors.white.withOpacity(0.6),
                fontSize: 16,
                height: 1.5,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 60),
            ElevatedButton(
              onPressed: () {
                // In a real app, you might want to restart the app or navigate to home
                // For now, we provide a way to go back if possible
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primaryColor,
                minimumSize: const Size(160, 54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                elevation: 0,
              ),
              child: const Text(
                'GO BACK',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
