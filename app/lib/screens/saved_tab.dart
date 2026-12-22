import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/catalog_provider.dart';
import '../providers/nav_provider.dart';
import '../providers/saved_provider.dart';
import '../widgets/pill.dart';
import '../widgets/product_grid.dart';
import '../widgets/screen_head.dart';
import '../widgets/state_views.dart';

class SavedTab extends StatelessWidget {
  const SavedTab({super.key});

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final saved = context.watch<SavedProvider>();
    final products = catalog.products.where((p) => saved.isSaved(p.id)).toList();

    Widget body;
    if (catalog.state == LoadState.error && catalog.products.isEmpty) {
      body = ErrorView(
        message: catalog.error ?? 'Could not load saved items.',
        isNetwork: catalog.errorIsNetwork,
        onRetry: () => catalog.load(),
      );
    } else if (catalog.state != LoadState.loaded && catalog.products.isEmpty) {
      body = const LoadingView();
    } else if (products.isEmpty) {
      body = EmptyView(
        emoji: '♡',
        title: 'Save your favourites',
        message: 'Tap the heart on any listing to keep it here and come back later.',
        buttonLabel: 'Explore marketplace',
        onPressed: () => context.read<NavProvider>().setTab(0),
      );
    } else {
      body = ProductGrid(products: products);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(17, 17, 17, 24),
      children: [
        ScreenHead(title: 'Saved items', trailing: Pill('${products.length} saved')),
        body,
      ],
    );
  }
}
