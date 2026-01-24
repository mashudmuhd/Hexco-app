import 'package:flutter/material.dart';
import 'package:hexco_app/core/configs/style_manager/font_style.dart';
import 'package:hexco_app/core/configs/theme/app_colors.dart';

class TextfieldWidget extends StatelessWidget {
  const TextfieldWidget({
    super.key,
    required this.label,
    this.bgColor,
    this.icon,
    required this.controller,
    this.isObscure,
    this.suffixIcon,
  });
  final String label;
  final Color? bgColor;
  final IconData? icon;
  final TextEditingController controller;
  final bool? isObscure;
  final Widget? suffixIcon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextField(
        obscureText: isObscure ?? false,
        controller: controller,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: label,
          hintStyle: getRegularTextStyle(),
          filled: true,
          fillColor: bgColor ?? AppColors.primaryColor,
          prefixIcon: Icon(
            icon,
            color: Colors.white,
          ),
          suffixIcon: suffixIcon,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20.0),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}
