import 'package:flutter/material.dart';

class RoundedContainerCard extends StatelessWidget {
  final Color colorBG;
  final double? height;
  final double? width;
  final EdgeInsetsGeometry? padding;
  final Widget child;

  const RoundedContainerCard({
    this.colorBG = Colors.white,
    this.height,
    this.width,
    this.padding,
    required this.child,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      padding: padding ?? const EdgeInsets.all(16.0),
      constraints: height == null
          ? const BoxConstraints(
        minWidth: double.infinity,
      )
          : null,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: colorBG,
      ),
      child: height == null
          ? IntrinsicHeight(child: child)
          : child,
    );
  }
}