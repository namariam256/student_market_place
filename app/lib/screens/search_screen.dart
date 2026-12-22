import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/catalog_provider.dart';
import '../providers/filters_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/campus_scaffold.dart';
import '../widgets/pill.dart';
import '../widgets/product_grid.dart';
import '../widgets/screen_head.dart';
import '../widgets/state_views.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: context.read<FiltersProvider>().query);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final filters = context.watch<FiltersProvider>();
    final results = catalog.filtered(
      query: filters.query,
      categoryId: filters.categoryId,
      location: filters.location,
    );

    Widget grid;
    if (catalog.state == LoadState.error && catalog.products.isEmpty) {
      grid = ErrorView(
        message: catalog.error ?? 'Could not load ads.',
        isNetwork: catalog.errorIsNetwork,
        onRetry: () => catalog.load(),
      );
    } else if (catalog.state == LoadState.loading && catalog.products.isEmpty) {
      grid = const LoadingView();
    } else if (results.isEmpty) {
      grid = const EmptyView(
        emoji: '🔎',
        title: 'No products found',
        message: 'Try another word or choose a different category.',
      );
    } else {
      grid = ProductGrid(products: results);
    }

    return CampusScaffold(
      onSearchScreen: true,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(17, 17, 17, 24),
        children: [
          ScreenHead(title: 'Discover products', onBack: () => Navigator.of(context).pop()),
          Container(
            height: 47,
            margin: const EdgeInsets.symmetric(vertical: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.line),
            ),
            child: Row(
              children: [
                const Icon(Icons.search, size: 19, color: AppColors.muted),
                const SizedBox(width: 9),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: AppText.body(size: 13),
                    onChanged: (v) => context.read<FiltersProvider>().setQuery(v),
                    decoration: InputDecoration.collapsed(
                      hintText: 'What are you looking for?',
                      hintStyle: AppText.body(size: 13, color: const Color(0xFF9AA39E)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 28,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _FilterPill('All', filters.categoryId == null, () => filters.setCategory(null)),
                for (final c in catalog.categories) ...[
                  const SizedBox(width: 7),
                  _FilterPill(c.name, filters.categoryId == c.id, () => filters.setCategory(c.id)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 15),
          grid,
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill(this.label, this.selected, this.onTap);
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Pill(label, kind: selected ? PillKind.green : PillKind.neutral),
    );
  }
}
