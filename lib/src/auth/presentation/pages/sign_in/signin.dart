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
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hexco_app/service_locator.dart';
import 'package:hexco_app/common/widgets/loading/modern_loading.dart';
import 'package:hexco_app/common/widgets/notifications/app_notifications.dart';
import 'package:hexco_app/core/configs/theme/app_colors.dart';

class SiginPage extends StatefulWidget {
  const SiginPage({super.key});

  @override
  State<SiginPage> createState() => _SiginPageState();
}

class _SiginPageState extends State<SiginPage> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _isPasswordVisible = false;
  bool _rememberMe = false;

  @override
  void initState() {
    super.initState();
    _loadSavedEmail();
  }

  Future<void> _loadSavedEmail() async {
    final prefs = sl<SharedPreferences>();
    final savedEmail = prefs.getString('saved_email');
    if (savedEmail != null && savedEmail.isNotEmpty) {
      setState(() {
        _email.text = savedEmail;
        _rememberMe = true;
      });
    }
  }

  Future<void> _handleRememberMe(String email) async {
    final prefs = sl<SharedPreferences>();
    if (_rememberMe) {
      await prefs.setString('saved_email', email);
    } else {
      await prefs.remove('saved_email');
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _showForgotPasswordDialog(BuildContext context) {
    final TextEditingController resetEmailController =
        TextEditingController(text: _email.text);
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) => const SizedBox(),
      transitionBuilder: (dialogContext, anim1, anim2, child) {
        return Transform.scale(
          scale: anim1.value,
          child: Opacity(
            opacity: anim1.value,
            child: Center(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 30),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: BackdropFilter(
                    filter: ColorFilter.mode(
                        Colors.black.withOpacity(0.1), BlendMode.dst),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.backgroundColor.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(28),
                        border:
                            Border.all(color: Colors.white.withOpacity(0.1)),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Reset Password',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 16),
                            const Text(
                                'Enter your email address to receive a password reset link.',
                                style: TextStyle(color: Colors.white70),
                                textAlign: TextAlign.center),
                            const SizedBox(height: 20),
                            TextfieldWidget(
                                controller: resetEmailController,
                                label: 'Email',
                                icon: Icons.email_outlined),
                            const SizedBox(height: 24),
                            BlocProvider.value(
                              value: context.read<SigninCubit>(),
                              child: BlocConsumer<SigninCubit, SignInState>(
                                listener: (ctx, state) {
                                  if (state is PasswordResetSuccess)
                                    Navigator.pop(dialogContext);
                                },
                                builder: (ctx, state) {
                                  if (state is SignInLoading)
                                    return const ModernLoading(size: 40);
                                  return Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      TextButton(
                                          onPressed: () =>
                                              Navigator.pop(dialogContext),
                                          child: const Text('Cancel')),
                                      const SizedBox(width: 8),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                AppColors.primaryColor,
                                            foregroundColor: Colors.white),
                                        onPressed: () => ctx
                                            .read<SigninCubit>()
                                            .resetPassword(resetEmailController
                                                .text
                                                .trim()),
                                        child: const Text('Send Link'),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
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
                  AppNotifications.showPremiumSnackBar(context, state.error,
                      isError: true);
                } else if (state is SignInSuccess) {
                  _handleRememberMe(_email.text);
                  AppNotifications.showPremiumSnackBar(
                      context, 'Signed in successfully!');
                  context.push('/main-page');
                } else if (state is PasswordResetSuccess) {
                  AppNotifications.showPremiumSnackBar(
                      context, 'Password reset link sent! Check your email.');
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
                    Row(
                      children: [
                        Checkbox(
                          value: _rememberMe,
                          onChanged: (val) {
                            setState(() {
                              _rememberMe = val ?? false;
                            });
                          },
                          checkColor:
                              Colors.black, // Visible on white background
                          activeColor: Colors.white,
                          side: const BorderSide(color: Colors.white),
                        ),
                        Text("Remember me", style: getRegularTextStyle()),
                        const Spacer(),
                        InkWell(
                          onTap: () => _showForgotPasswordDialog(context),
                          child: Text("Forgot password ?",
                              style: getRegularTextStyle()),
                        ),
                      ],
                    ),
                    const SizedBox(height: 81),
                    AppButton(
                      buttonText: "SIGN IN",
                      isLoading: state is SignInLoading,
                      onPressed: () {
                        context.read<SigninCubit>().signIn(
                              SiginInRequest(
                                email: _email.text,
                                password: _password.text,
                              ),
                            );
                      },
                    ),
                    Center(
                      child: InkWell(
                        onTap: () {
                          context.push('/sign-up');
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            "Don’t have an account? Sign Up",
                            style: getRegularTextStyle(),
                          ),
                        ),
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
