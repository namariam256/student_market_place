import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/nav_provider.dart';
import '../providers/session_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/avatar.dart';
import '../widgets/card_box.dart';
import '../widgets/screen_head.dart';
import '../widgets/toast.dart';
import 'help_screen.dart';
import 'my_listings_screen.dart';
import 'settings_screen.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  void _push(BuildContext context, Widget page) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final user = context.watch<SessionProvider>().user;
    final nav = context.read<NavProvider>();
    final menu = <(IconData, String, VoidCallback)>[
      (Icons.list_alt_outlined, 'My orders', () => nav.setTab(3)),
      (Icons.favorite_border, 'Saved items', () => nav.setTab(1)),
      (Icons.add, 'My listings', () => _push(context, const MyListingsScreen())),
      (Icons.settings_outlined, 'App settings', () => _push(context, const SettingsScreen())),
      (Icons.help_outline, 'Help & support', () => _push(context, const HelpScreen())),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(17, 17, 17, 24),
      children: [
        ScreenHead(
          title: 'My account',
          spread: true,
          trailing: GestureDetector(
            onTap: () => _push(context, const SettingsScreen()),
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: Text('Settings ⚙',
                  style: AppText.body(size: 12, weight: FontWeight.w800, color: AppColors.green)),
            ),
          ),
        ),
        CardBox(
          child: Column(
            children: [
              Row(
                children: [
                  Avatar(name: user?.name ?? 'S', size: 54, fontSize: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user?.name ?? 'Student',
                            style: AppText.body(size: 16, weight: FontWeight.w700)),
                        Text(user?.email ?? '',
                            style: AppText.body(size: 10, color: AppColors.muted)),
                        const SizedBox(height: 4),
                        Text('Student Marketplace member',
                            style: AppText.body(size: 10, color: AppColors.green)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              AppButton(
                label: 'Edit profile',
                kind: AppButtonKind.secondary,
                onPressed: () =>
                    showToast(context, 'Profile editing will be connected to the backend later'),
              ),
            ],
          ),
        ),
        CardBox(
          child: Column(
            children: [
              for (final (icon, label, onTap) in menu)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onTap,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: const BoxDecoration(
                      border: Border(bottom: BorderSide(color: AppColors.line)),
                    ),
                    child: Row(
                      children: [
                        Icon(icon, size: 20, color: AppColors.green),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(label, style: AppText.body(size: 12, weight: FontWeight.w700)),
                        ),
                        const Icon(Icons.chevron_right, size: 20, color: AppColors.muted),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        AppButton(
          label: 'Sign out',
          kind: AppButtonKind.danger,
          onPressed: () async {
            await context.read<SessionProvider>().logout();
          },
        ),
      ],
    );
  }
}
