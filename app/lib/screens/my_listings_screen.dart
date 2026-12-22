import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/catalog_provider.dart';
import '../providers/session_provider.dart';
import '../services/api_client.dart';
import '../services/product_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/campus_scaffold.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/product_grid.dart';
import '../widgets/screen_head.dart';
import '../widgets/state_views.dart';
import '../widgets/toast.dart';
import '../models/product.dart';
import 'edit_listing_screen.dart';
import 'sell_listing_screen.dart';

class MyListingsScreen extends StatelessWidget {
  const MyListingsScreen({super.key});

  Future<void> _delete(BuildContext context, Product p) async {
    final ok = await confirmDialog(
      context,
      title: 'Delete this listing?',
      message: '"${p.name}" will be removed from the marketplace.',
      confirmLabel: 'Delete',
    );
    if (!ok || !context.mounted) return;
    final service = context.read<ProductService>();
    final catalog = context.read<CatalogProvider>();
    try {
      await service.delete(p.id);
      await catalog.load(silent: true);
      if (context.mounted) showToast(context, 'Listing deleted');
    } on ApiException catch (e) {
      if (context.mounted) showToast(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final userId = context.watch<SessionProvider>().user?.id;
    final mine = catalog.products.where((p) => p.sellerId == userId).toList();

    Widget body;
    if (catalog.state == LoadState.error && catalog.products.isEmpty) {
      body = ErrorView(
        message: catalog.error ?? 'Could not load your listings.',
        isNetwork: catalog.errorIsNetwork,
        onRetry: () => catalog.load(),
      );
    } else if (catalog.state != LoadState.loaded && catalog.products.isEmpty) {
      body = const LoadingView();
    } else if (mine.isEmpty) {
      body = EmptyView(
        emoji: '🏷️',
        title: 'No listings yet',
        message: 'Start selling items you no longer need.',
        buttonLabel: 'Create a listing',
        onPressed: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const SellListingScreen())),
      );
    } else {
      body = ProductGrid(
        products: mine,
        footerBuilder: (p) => Row(
          children: [
            Expanded(
              child: AppButton(
                label: 'Edit',
                kind: AppButtonKind.secondary,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => EditListingScreen(product: p)),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppButton(
                label: 'Delete',
                kind: AppButtonKind.danger,
                onPressed: () => _delete(context, p),
              ),
            ),
          ],
        ),
      );
    }

    return CampusScaffold(
      body: RefreshIndicator(
        color: AppColors.green,
        onRefresh: () => catalog.load(silent: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(17, 17, 17, 24),
          children: [
            ScreenHead(
              title: 'My listings',
              spread: true,
              onBack: () => Navigator.of(context).pop(),
              trailing: GestureDetector(
                onTap: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => const SellListingScreen())),
                child: Padding(
                  padding: const EdgeInsets.all(5),
                  child: Text('＋ Add',
                      style: AppText.body(
                          size: 12, weight: FontWeight.w800, color: AppColors.green)),
                ),
              ),
            ),
            body,
          ],
        ),
      ),
    );
  }
}
