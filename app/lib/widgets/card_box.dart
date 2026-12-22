import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The prototype's `.card`.
class CardBox extends StatelessWidget {
  const CardBox({
    super.key,
    required this.child,
    this.color = Colors.white,
    this.borderColor = AppColors.line,
    this.margin = const EdgeInsets.only(bottom: 12),
    this.padding = const EdgeInsets.all(14),
  });

  final Widget child;
  final Color color;
  final Color borderColor;
  final EdgeInsets margin;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: borderColor),
      ),
      child: child,
    );
  }
}
