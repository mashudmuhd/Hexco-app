import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hexco_app/core/configs/assets/app_images.dart';
import 'package:hexco_app/common/widgets/loading/lottie_loading.dart';

class SocialIconsRow extends StatelessWidget {
  final double iconSize;
  final VoidCallback? onGooglePressed;
  final VoidCallback? onFacebookPressed;
  final VoidCallback? onXPressed;

  const SocialIconsRow({
    super.key,
    this.iconSize = 32.0,
    this.onGooglePressed,
    this.onFacebookPressed,
    this.onXPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Row(
            children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: Text(
                  'or sign in with',
                  style: GoogleFonts.poppins(color: Colors.white),
                ),
              ),
              const Expanded(child: Divider()),
            ],
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (onGooglePressed != null)
              _buildSvgIcon(AppImages.googleLogo, onGooglePressed),
            if (onFacebookPressed != null)
              _buildSvgIcon(AppImages.fbLogo, onFacebookPressed),
            if (onXPressed != null) _buildSvgIcon(AppImages.xLogo, onXPressed),
          ],
        ),
      ],
    );
  }

  Widget _buildSvgIcon(String assetPath, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 10),
        child: Container(
          height: iconSize + 20, // Add some breathing room for the circle
          width: iconSize + 20,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: SizedBox(
              height: iconSize,
              width: iconSize,
              child: SvgPicture.asset(
                assetPath,
                fit: BoxFit.contain,
                placeholderBuilder: (BuildContext context) => const SizedBox(
                  height: 10,
                  width: 10,
                  child: LottieLoading(size: 10),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
