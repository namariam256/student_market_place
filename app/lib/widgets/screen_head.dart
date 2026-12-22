import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class BackSquare extends StatelessWidget {
  const BackSquare({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 35,
        height: 35,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: AppColors.line),
        ),
        child: const Icon(Icons.chevron_left, size: 22, color: AppColors.ink),
      ),
    );
  }
}

class IconSquare extends StatelessWidget {
  const IconSquare({super.key, required this.icon, required this.onTap, this.color = AppColors.ink, this.badge = 0});
  final IconData icon;
  final VoidCallback onTap;
  final Color color;
  final int badge;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: AppColors.line),
            ),
            child: Icon(icon, size: 19, color: color),
          ),
          if (badge > 0)
            Positioned(
              right: -3,
              top: -4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF6A52),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Text('$badge',
                    style: AppText.body(size: 9, weight: FontWeight.w800, color: Colors.white)),
              ),
            ),
        ],
      ),
    );
  }
}

/// The prototype's `.screenhead`.
class ScreenHead extends StatelessWidget {
  const ScreenHead({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.trailing,
    this.spread = false,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;

  /// A widget placed right after the title (pill) or at the far right when [spread].
  final Widget? trailing;
  final bool spread;

  @override
  Widget build(BuildContext context) {
    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: AppText.body(size: 16, weight: FontWeight.w700)),
        if (subtitle != null)
          Text(subtitle!, style: AppText.body(size: 10, color: AppColors.muted)),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          if (onBack != null) ...[BackSquare(onTap: onBack!), const SizedBox(width: 10)],
          if (spread) Expanded(child: titleBlock) else titleBlock,
          if (trailing != null) ...[
            if (!spread) const SizedBox(width: 10),
            trailing!,
          ],
        ],
      ),
    );
  }
}

/// "Browse categories ........ All ads" row.
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.actionLabel, this.onAction});
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 11),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: AppText.head()),
          if (actionLabel != null)
            GestureDetector(
              onTap: onAction,
              child: Padding(
                padding: const EdgeInsets.all(5),
                child: Text(actionLabel!,
                    style: AppText.body(size: 12, weight: FontWeight.w800, color: AppColors.green)),
              ),
            ),
        ],
      ),
    );
  }
}
