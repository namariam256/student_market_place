import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum PillKind { neutral, green, orange }

class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, this.kind = PillKind.neutral});
  final String text;
  final PillKind kind;

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    switch (kind) {
      case PillKind.green:
        bg = AppColors.pillGreenBg;
        fg = AppColors.pillGreenText;
        break;
      case PillKind.orange:
        bg = AppColors.pillOrangeBg;
        fg = AppColors.pillOrangeText;
        break;
      case PillKind.neutral:
        bg = AppColors.pillBg;
        fg = AppColors.pillText;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
      child: Text(text, style: AppText.body(size: 10, weight: FontWeight.w800, color: fg)),
    );
  }
}

/// The small green category tag shown on the product detail screen.
class TagLabel extends StatelessWidget {
  const TagLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.tagBg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(text,
          style: AppText.body(size: 9, weight: FontWeight.w800, color: AppColors.tagText)),
    );
  }
}
