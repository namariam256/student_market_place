import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/catalog_provider.dart';
import '../providers/filters_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/product_grid.dart';
import '../widgets/state_views.dart';
import 'search_screen.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final filters = context.watch<FiltersProvider>();
    final products = catalog.filtered(
      query: filters.query,
      categoryId: filters.categoryId,
      location: filters.location,
    );

    Widget listing;
    if ((catalog.state == LoadState.loading || catalog.state == LoadState.idle) &&
        catalog.products.isEmpty) {
      listing = const LoadingView(message: 'Loading ads...');
    } else if (catalog.state == LoadState.error && catalog.products.isEmpty) {
      listing = ErrorView(
        message: catalog.error ?? 'Could not load ads.',
        isNetwork: catalog.errorIsNetwork,
        onRetry: () => catalog.load(),
      );
    } else if (products.isEmpty) {
      listing = const Padding(
        padding: EdgeInsets.symmetric(vertical: 45, horizontal: 20),
        child: Center(
          child: Text('No ads found. Try another search.',
              style: TextStyle(fontSize: 12, color: AppColors.muted)),
        ),
      );
    } else {
      listing = ProductGrid(products: products);
    }

    return RefreshIndicator(
      color: AppColors.green,
      onRefresh: () => catalog.load(silent: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(17, 17, 17, 24),
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 5, bottom: 15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Trending ads', style: AppText.body(size: 18, weight: FontWeight.w700)),
                GestureDetector(
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => const SearchScreen())),
                  child: Container(
                    width: 39,
                    height: 39,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: const Color(0xFFE3EAEE)),
                    ),
                    child: const Icon(Icons.view_agenda_outlined, size: 19, color: AppColors.ink),
                  ),
                ),
              ],
            ),
          ),
          listing,
        ],
      ),
    );
  }
}
