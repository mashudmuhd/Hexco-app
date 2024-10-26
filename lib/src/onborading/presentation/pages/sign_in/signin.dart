import 'package:flutter/material.dart';
import 'package:hexco_app/common/widgets/button/app_button.dart';
import 'package:hexco_app/common/widgets/text_field/textfield.dart';
import 'package:hexco_app/core/configs/style_manager/font_style.dart';

class SiginPage extends StatelessWidget {
  const SiginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Welcome \nback",
                style: getCustomTitleText(),
              ),
              Text(
                "Hey! Good to see you again",
                style: getRegularTextStyle(),
              ),
              const SizedBox(height: 84),
              const TextfieldWidget(
                label: "Email",
                icon: Icons.email_outlined,
              ),
              const TextfieldWidget(
                label: "Password",
                icon: Icons.key_outlined,
              ),
              Row(
                children: [
                  Checkbox(
                    value: false,
                    onChanged: (val) {},
                    checkColor: Colors.white,
                    activeColor: Colors.white,
                    side: const BorderSide(color: Colors.white),
                  ),
                  Text("Remember me", style: getRegularTextStyle()),
                  const Spacer(),
                  Text("Forgot password ?", style: getRegularTextStyle()),
                ],
              ),
              const SizedBox(height: 81),
              AppButton(buttonText: "SIGN IN", onPressed: () {}),
              Center(
                child: Text(
                  "Don’t have an account? Sign Up",
                  style: getRegularTextStyle(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
