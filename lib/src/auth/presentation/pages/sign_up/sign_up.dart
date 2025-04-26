import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hexco_app/common/widgets/button/app_button.dart';
import 'package:hexco_app/common/widgets/text_field/textfield.dart';
import 'package:hexco_app/core/configs/style_manager/font_style.dart';
import 'package:hexco_app/src/auth/data/models/create_user_request.dart';
import 'package:hexco_app/src/auth/presentation/bloc/sign_up/sign_up_cubit.dart';

class SignUpPage extends StatelessWidget {
  SignUpPage({super.key});

  final TextEditingController _fullName = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirmPassword = TextEditingController();
  final TextEditingController _skill = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SignUpCubit(),
      child: Scaffold(
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: BlocConsumer<SignUpCubit, SignUpState>(
              listener: (context, state) {
                if (state is SignUpFailure) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(state.error)),
                  );
                } else if (state is SignUpSuccess) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Signup successful!')),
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
                      "Sign Up \nPage",
                      style: getCustomTitleText(),
                    ),
                    Text(
                      "Hello! let’s join with us",
                      style: getRegularTextStyle(),
                    ),
                    const SizedBox(height: 84),
                    TextfieldWidget(
                      controller: _fullName,
                      label: "Full Name",
                      icon: Icons.person_outline,
                    ),
                    TextfieldWidget(
                      controller: _skill,
                      label: "Skill",
                      icon: Icons.work_outline,
                    ),
                    TextfieldWidget(
                      controller: _email,
                      label: "Email",
                      icon: Icons.email_outlined,
                    ),
                    
                    TextfieldWidget(
                      controller: _password,
                      label: "Password",
                      icon: Icons.key_outlined,
                      isObscure: true,
                    ),
                    TextfieldWidget(
                      controller: _confirmPassword,
                      label: "Confirm Password",
                      icon: Icons.key_outlined,
                      isObscure: true,
                    ),
                    const SizedBox(height: 81),
                    if (state is SignUpLoading)
                      const Center(child: CircularProgressIndicator())
                    else
                      AppButton(
                        buttonText: "SIGN UP",
                        onPressed: () {
                          context.read<SignUpCubit>().signUp(
                            CreateUserRequest(
                              fullName: _fullName.text,
                              skill: _skill.text,
                              email: _email.text,
                              password: _password.text,
                            ),
                            _confirmPassword.text,
                          );
                        },
                      ),
                    Center(
                      child: Text(
                        "You already have an account? Sign in",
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
