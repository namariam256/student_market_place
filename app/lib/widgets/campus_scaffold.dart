import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'classified_header.dart';

/// Green header + body. Used by every pushed screen (detail, cart, checkout, ...).
class CampusScaffold extends StatelessWidget {
  const CampusScaffold({super.key, required this.body, this.onSearchScreen = false});
  final Widget body;
  final bool onSearchScreen;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          ClassifiedHeader(onSearchScreen: onSearchScreen),
          Expanded(child: body),
        ],
      ),
    );
  }
}
