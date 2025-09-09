import 'package:flutter/material.dart';

AppBar customAppBar(BuildContext context, String? text, List<Widget>? actions) {
  return AppBar(
    foregroundColor: Colors.green,
    backgroundColor: Colors.transparent,
    centerTitle: true,
    title: Text(
      text ?? "",
      style: const TextStyle(
          fontSize: 16, fontWeight: FontWeight.w600, color: Colors.green),
    ),
    leading: IconButton(
      icon: const Icon(Icons.chevron_left),
      onPressed: () {
        Navigator.of(context).pop();
      },
    ),
    actions: actions ?? [],
  );
}
