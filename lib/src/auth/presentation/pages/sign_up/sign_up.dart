import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hexco_app/common/widgets/button/app_button.dart';
import 'package:hexco_app/common/widgets/text_field/textfield.dart';
import 'package:hexco_app/core/configs/style_manager/font_style.dart';
import 'package:hexco_app/src/auth/data/models/create_user_request.dart';
import 'package:hexco_app/src/auth/presentation/bloc/sign_up/sign_up_cubit.dart';
import 'package:hexco_app/common/widgets/notifications/app_notifications.dart';
import 'package:image_picker/image_picker.dart';
import 'package:hexco_app/core/configs/theme/app_colors.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final TextEditingController _fullName = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirmPassword = TextEditingController();
  final TextEditingController _skill = TextEditingController();

  String? _selectedImagePath;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _selectedImagePath = image.path;
      });
    }
  }

  @override
  void dispose() {
    _fullName.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    _skill.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SignUpCubit(),
      child: Scaffold(
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: BlocConsumer<SignUpCubit, SignUpState>(
              listener: (context, state) {
                if (state is SignUpFailure) {
                  AppNotifications.showPremiumSnackBar(context, state.error,
                      isError: true);
                } else if (state is SignUpSuccess) {
                  AppNotifications.showPremiumSnackBar(
                      context, 'Account created successfully!');
                  context.pushReplacement('/main-page');
                }
              },
              builder: (context, state) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 40),
                    Text(
                      "Sign Up \nPage",
                      style: getCustomTitleText(),
                    ),
                    Text(
                      "Hello! let’s join with us",
                      style: getRegularTextStyle(),
                    ),
                    const SizedBox(height: 40),
                    // Image Picker Widget
                    Center(
                      child: GestureDetector(
                        onTap: _pickImage,
                        child: Stack(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: Colors.white.withOpacity(0.5),
                                    width: 1),
                              ),
                              child: CircleAvatar(
                                radius: 50,
                                backgroundColor: Colors.white10,
                                backgroundImage: _selectedImagePath != null
                                    ? FileImage(File(_selectedImagePath!))
                                    : null,
                                child: _selectedImagePath == null
                                    ? const Icon(Icons.person,
                                        size: 60, color: Colors.white)
                                    : null,
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                  color: AppColors.primaryColor,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.camera_alt_rounded,
                                    color: Colors.white, size: 20),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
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
                      isObscure: !_isPasswordVisible,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _isPasswordVisible
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: Colors.white,
                        ),
                        onPressed: () {
                          setState(() {
                            _isPasswordVisible = !_isPasswordVisible;
                          });
                        },
                      ),
                    ),
                    TextfieldWidget(
                      controller: _confirmPassword,
                      label: "Confirm Password",
                      icon: Icons.key_outlined,
                      isObscure: !_isConfirmPasswordVisible,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _isConfirmPasswordVisible
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: Colors.white,
                        ),
                        onPressed: () {
                          setState(() {
                            _isConfirmPasswordVisible =
                                !_isConfirmPasswordVisible;
                          });
                        },
                      ),
                    ),
                    const SizedBox(height: 50),
                    AppButton(
                      buttonText: "SIGN UP",
                      isLoading: state is SignUpLoading,
                      onPressed: () {
                        if (_fullName.text.trim().isEmpty) {
                          AppNotifications.showPremiumSnackBar(
                              context, 'Full Name is required',
                              isError: true);
                          return;
                        }
                        if (_skill.text.trim().isEmpty) {
                          AppNotifications.showPremiumSnackBar(
                              context, 'Skill field is required',
                              isError: true);
                          return;
                        }

                        context.read<SignUpCubit>().signUp(
                              CreateUserRequest(
                                fullName: _fullName.text,
                                skill: _skill.text,
                                email: _email.text,
                                password: _password.text,
                                profileImage: _selectedImagePath,
                              ),
                              _confirmPassword.text,
                            );
                      },
                    ),
                    Center(
                      child: GestureDetector(
                        onTap: () => context.pop(),
                        child: Text(
                          "You already have an account? Sign in",
                          style: getRegularTextStyle(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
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
