import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Text(title, style: AppText.head(size: 17)),
      content: Text(message, style: AppText.body(size: 13, color: AppColors.muted, height: 1.5)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text('Cancel', style: AppText.body(size: 13, weight: FontWeight.w800, color: AppColors.muted)),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(confirmLabel, style: AppText.body(size: 13, weight: FontWeight.w800, color: AppColors.danger)),
        ),
      ],
    ),
  );
  return result ?? false;
}
