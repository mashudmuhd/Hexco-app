import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hexco_app/common/widgets/button/app_button.dart';
import 'package:hexco_app/common/widgets/text_field/textfield.dart';
import 'package:hexco_app/core/configs/app_strings/app_strings.dart';
import 'package:hexco_app/core/configs/style_manager/font_style.dart';
import 'package:hexco_app/src/auth/data/models/create_user_request.dart';
import 'package:hexco_app/src/auth/presentation/bloc/sign_in/signin_cubit.dart';
import 'package:logger/logger.dart';

class SiginPage extends StatelessWidget {
  SiginPage({super.key});

  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  @override
  Widget build(BuildContext context) {
    print("signed in");
    return BlocProvider(
      create: (context) => SigninCubit(),
      child: Scaffold(
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: BlocConsumer<SigninCubit, SignInState>(
              listener: (context, state) {
               if (state is SignInFailure) {
                Logger().w(state.error);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(state.error)),
                  );
                } else if (state is SignInSuccess) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('SignIn successful!')),
                  );
                  context.push('/main-page');
                }
              },
              builder: (context, state) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Welcome \nback",
                      style: getCustomTitleText(),
                    ),
                    Text(
                      AppStrings.heyGoodToSeeYou,
                      style: getRegularTextStyle(),
                    ),
                    const SizedBox(height: 84),
                    TextfieldWidget(
                      controller: _email,
                      label: "Email",
                      icon: Icons.email_outlined,
                    ),
                    TextfieldWidget(
                      controller: _password,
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
                    if(state is SignInLoading)
                    const Center(child: CircularProgressIndicator())
                    else
                      AppButton(
                        buttonText: "SIGN IN",
                        onPressed: () {
                          context.read<SigninCubit>().signIn(
                            SiginInRequest(
                              email: _email.text,
                              password: _password.text,
                            ),
                          );
                        }),
                  
                    Center(
                      child: Text(
                        "Don’t have an account? Sign Up",
                        style: getRegularTextStyle(),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
