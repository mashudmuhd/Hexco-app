import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hexco_app/common/widgets/button/app_button.dart';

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
                style: GoogleFonts.stoke(
                    fontSize: 41,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
              Text("Start with sign up or sign in",
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    color: Colors.white,
                  )),
                  SizedBox(height: 115,),
              AppButton(buttonText: "SIGN IN", onPressed: () {}),
              AppButton(buttonText: "SIGN UP", onPressed: () {}),
            ],
          ),
        ),
      ),
    );
  }
}
