import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/catalog_provider.dart';
import '../providers/nav_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/classified_header.dart';
import 'home_tab.dart';
import 'orders_tab.dart';
import 'profile_tab.dart';
import 'saved_tab.dart';
import 'sell_tab.dart';

/// Green header + the five tabs + bottom navigation.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<CatalogProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final tab = context.watch<NavProvider>().tab;
    final Widget body;
    switch (tab) {
      case 1:
        body = const SavedTab();
        break;
      case 2:
        body = const SellTab();
        break;
      case 3:
        body = const OrdersTab();
        break;
      case 4:
        body = const ProfileTab();
        break;
      default:
        body = const HomeTab();
    }
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          const ClassifiedHeader(),
          Expanded(child: body),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        current: tab,
        onTap: (i) => context.read<NavProvider>().setTab(i),
      ),
    );
  }
}
