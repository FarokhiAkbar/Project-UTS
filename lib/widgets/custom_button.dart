import 'package:flutter/material.dart';
import 'dart:async';
import '../constants/colors.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final FutureOr<void> Function()? onPressed;
  final bool isOutlined;
  final Color? backgroundColor;
  final Color? textColor;

  const CustomButton({
    Key? key,
    required this.text,
    this.onPressed,
    this.isOutlined = false,
    this.backgroundColor,
    this.textColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: onPressed == null ? null : () { onPressed!(); },
        style: ElevatedButton.styleFrom(
          backgroundColor: isOutlined
              ? Colors.transparent
              : (backgroundColor ?? AppColors.primaryBlue),
          foregroundColor: textColor ?? AppColors.white,
          elevation: isOutlined ? 0 : 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(0), // Changed to 0
            side: isOutlined
                ? BorderSide(color: textColor ?? AppColors.primaryBlue, width: 2)
                : BorderSide.none,
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
            color: textColor ?? AppColors.white,
          ),
        ),
      ),
    );
  }
}