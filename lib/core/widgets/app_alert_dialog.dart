import 'package:flutter/material.dart';

Future<void> showAppAlertDialog(
  BuildContext context, {
  required String message,
  String title = 'Notification',
  VoidCallback? onOk,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: onOk ?? () => Navigator.of(context).pop(),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}
