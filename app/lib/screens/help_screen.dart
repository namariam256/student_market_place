import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/campus_scaffold.dart';
import '../widgets/card_box.dart';
import '../widgets/screen_head.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bodyStyle = AppText.body(size: 11, color: AppColors.muted, height: 1.7);
    return CampusScaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(17, 17, 17, 24),
        children: [
          ScreenHead(title: 'Help & safety', onBack: () => Navigator.of(context).pop()),
          CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Shop safely on campus', style: AppText.head()),
                const SizedBox(height: 12),
                Text(
                  '• Meet in a public, well-lit campus location.\n'
                  '• Inspect the item before completing payment.\n'
                  '• Never share your mobile money PIN or password.\n'
                  '• Report suspicious listings to your campus administrator.',
                  style: bodyStyle,
                ),
              ],
            ),
          ),
          CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('About Student Marketplace', style: AppText.head()),
                const SizedBox(height: 12),
                Text('A student-to-student marketplace for your campus community.',
                    style: bodyStyle),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
