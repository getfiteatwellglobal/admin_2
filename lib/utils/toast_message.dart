import 'package:flutter/material.dart';

import 'colors.dart';

class ToastMessage {
  void showMessage(BuildContext context, String message) {
    final snackBar = SnackBar(
      content: Text(message),
      backgroundColor: AppColors.primaryColor,
    );

// Here, we will use the scaffold widget to show a snack bar.
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }
}
