import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum AppButtonKind { primary, secondary, outline, danger }

/// The prototype's `.btn`, `.btn.secondary`, `.btn.outline` and `.btn.danger`.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = AppButtonKind.primary,
    this.loading = false,
    this.fullWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonKind kind;
  final bool loading;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    BoxBorder? border;
    List<BoxShadow>? shadow;
    switch (kind) {
      case AppButtonKind.primary:
        bg = AppColors.green;
        fg = Colors.white;
        shadow = [
          BoxShadow(
            color: AppColors.green.withAlpha(38),
            blurRadius: 13,
            offset: const Offset(0, 5),
          ),
        ];
        break;
      case AppButtonKind.secondary:
        bg = AppColors.mint;
        fg = AppColors.green;
        break;
      case AppButtonKind.outline:
        bg = Colors.white;
        fg = AppColors.green;
        border = Border.all(color: AppColors.outlineBorder);
        break;
      case AppButtonKind.danger:
        bg = AppColors.dangerBg;
        fg = AppColors.danger;
        break;
    }
    final disabled = onPressed == null && !loading;
    final child = Opacity(
      opacity: disabled ? 0.5 : 1,
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(13),
          border: border,
          boxShadow: shadow,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(13),
            onTap: loading ? null : onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              child: Center(
                widthFactor: fullWidth ? null : 1,
                child: loading
                    ? SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                      )
                    : Text(
                        label,
                        textAlign: TextAlign.center,
                        style: AppText.body(size: 12, weight: FontWeight.w800, color: fg),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
    return fullWidth ? SizedBox(width: double.infinity, child: child) : child;
  }
}
