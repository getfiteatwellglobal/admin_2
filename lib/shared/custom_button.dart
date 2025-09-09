import 'package:flutter/material.dart';

import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final VoidCallback? onPressed; // Changed to nullable
  final String? text;
  final Color? textColor;
  final Color? backgroundColor;
  final Size? size;
  final double? radius;
  final bool isDisabled; // Added isDisabled parameter

  const CustomButton({
    super.key,
    required this.onPressed, // Now accepts null
    this.text,
    this.textColor,
    this.backgroundColor,
    this.size,
    this.radius,
    this.isDisabled = false, // Default value for isDisabled
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
        onPressed: isDisabled
            ? null
            : onPressed, // Disable button if isDisabled is true
        style: ElevatedButton.styleFrom(
          minimumSize: size ?? const Size(400, 50), // Default size
          backgroundColor: isDisabled
              ? Colors.grey // Disabled button color
              : backgroundColor ?? const Color(0xFF76B927), // Default color
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(
                Radius.circular(radius ?? 5)), // Default radius
          ),
        ),
        child: Text(
          text ?? 'Submit', // Default text
          style: TextStyle(
            color: textColor ?? Colors.white, // Default text color
          ),
        ));
  }
}
