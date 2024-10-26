import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hexco_app/common/widgets/button/app_button.dart';
import 'package:hexco_app/common/widgets/social_icon_widget/social_icon_widget.dart';
import 'package:hexco_app/common/widgets/text_field/textfield.dart';
import 'package:hexco_app/core/configs/style_manager/font_style.dart';

class GetStartedPage extends StatelessWidget {
  const GetStartedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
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
                  style:getRegularTextStyle()),
                 const SizedBox(height: 115,),
              AppButton(buttonText: "SIGN IN", onPressed: ()=> context.push('/sign-in')),
              AppButton(buttonText: "SIGN UP", onPressed: ()=> context.push('/sign-up')),
              const SocialIconsRow(),
            
            ],
          ),
        ),
      ),
    );
  }
}
