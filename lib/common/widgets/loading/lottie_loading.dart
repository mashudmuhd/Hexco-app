import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class LottieLoading extends StatelessWidget {
  final double size;
  const LottieLoading({super.key, this.size = 150});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Lottie.network(
        'https://lottie.host/54c3d791-d309-411a-9694-bad96b1b5e58/oESFj55iCH.json', // Updated to a more stable URL
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          // Robust fallback to a standard indicator if the link fails
          return SizedBox(
            width: size,
            height: size,
            child: const Center(
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            ),
          );
        },
      ),
    );
  }
}
