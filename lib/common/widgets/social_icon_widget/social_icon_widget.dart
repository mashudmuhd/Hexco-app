import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hexco_app/core/configs/assets/app_images.dart';
import 'package:hexco_app/core/configs/theme/app_colors.dart';

class SocialIconsRow extends StatelessWidget {
  final double iconSize;


  const SocialIconsRow({
    super.key,
    this.iconSize = 32.0,
  
  });

  @override
  Widget build(BuildContext context) {
    final List<Widget> socialIcons = [
      _buildSvgIcon(AppImages.googleLogo),
      _buildSvgIcon(AppImages.googleLogo),
      _buildSvgIcon(AppImages.googleLogo),
    ];

    return Column(
      children: [
         Padding(
          padding:const EdgeInsets.symmetric(horizontal: 30),
          child: Row(
            children: [
             const Expanded(child: Divider()),
              Padding(
                padding:const EdgeInsets.symmetric(horizontal: 5),
                child: Text('or sign in with',style: GoogleFonts.poppins(color: Colors.white),),
              ),
              const Expanded(child: Divider()),
            ],
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: socialIcons
        ),
      ],
    );
  }

  Widget _buildSvgIcon(String assetPath,) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0,vertical: 13),
      child:  SvgPicture.asset(
          assetPath,
          height: iconSize,
          width: iconSize,
        ),
      );
  }
}

