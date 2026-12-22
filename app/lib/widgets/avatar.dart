import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.name, this.size = 40, this.fontSize = 14});
  final String name;
  final double size;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final letter = name.trim().isEmpty ? 'S' : name.trim()[0].toUpperCase();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(color: AppColors.avatarBg, shape: BoxShape.circle),
      child: Text(letter,
          style: AppText.body(size: fontSize, weight: FontWeight.w800, color: AppColors.green)),
    );
  }
}
