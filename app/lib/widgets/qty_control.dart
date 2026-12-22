import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class QtyControl extends StatelessWidget {
  const QtyControl({super.key, required this.value, required this.onMinus, required this.onPlus});
  final int value;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  Widget _btn(IconData icon, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: AppColors.line),
          ),
          child: Icon(icon, size: 17, color: AppColors.ink),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _btn(Icons.remove, onMinus),
        const SizedBox(width: 12),
        Text('$value', style: AppText.body(size: 16, weight: FontWeight.w700)),
        const SizedBox(width: 12),
        _btn(Icons.add, onPlus),
      ],
    );
  }
}
