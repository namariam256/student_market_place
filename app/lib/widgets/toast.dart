import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Dark rounded toast like the prototype's `.toast`.
void showToast(BuildContext context, String message) {
  final m = ScaffoldMessenger.of(context);
  m.hideCurrentSnackBar();
  m.showSnackBar(
    SnackBar(
      content: Text(
        message,
        textAlign: TextAlign.center,
        style: AppText.body(size: 11, weight: FontWeight.w700, color: Colors.white),
      ),
      backgroundColor: AppColors.ink,
      behavior: SnackBarBehavior.floating,
      elevation: 6,
      margin: const EdgeInsets.fromLTRB(36, 0, 36, 24),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      duration: const Duration(milliseconds: 2500),
    ),
  );
}
