import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'app_button.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.message});
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 3, color: AppColors.green),
          ),
          if (message != null) ...[
            const SizedBox(height: 14),
            Text(message!, style: AppText.body(size: 12, color: AppColors.muted)),
          ],
        ],
      ),
    );
  }
}

/// Shown when a request fails, including when the server is off.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, required this.onRetry, this.isNetwork = false});
  final String message;
  final VoidCallback onRetry;
  final bool isNetwork;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      child: Column(
        children: [
          Text(isNetwork ? '📡' : '⚠️', style: const TextStyle(fontSize: 45)),
          const SizedBox(height: 12),
          Text(isNetwork ? "Can't reach the server" : 'Something went wrong',
              style: AppText.head(), textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(message,
              textAlign: TextAlign.center,
              style: AppText.body(size: 12, color: AppColors.muted, height: 1.6)),
          const SizedBox(height: 18),
          AppButton(label: 'Try again', onPressed: onRetry, fullWidth: false),
        ],
      ),
    );
  }
}

/// The prototype's `.empty` block.
class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.emoji,
    required this.title,
    required this.message,
    this.buttonLabel,
    this.onPressed,
  });
  final String emoji;
  final String title;
  final String message;
  final String? buttonLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 45, horizontal: 20),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 45)),
          const SizedBox(height: 12),
          Text(title, style: AppText.head(), textAlign: TextAlign.center),
          const SizedBox(height: 12),
          Text(message,
              textAlign: TextAlign.center,
              style: AppText.body(size: 12, color: AppColors.muted, height: 1.6)),
          if (buttonLabel != null) ...[
            const SizedBox(height: 16),
            AppButton(label: buttonLabel!, onPressed: onPressed, fullWidth: false),
          ],
        ],
      ),
    );
  }
}
