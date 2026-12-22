import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/catalog_provider.dart';
import '../providers/filters_provider.dart';
import '../screens/search_screen.dart';
import '../theme/app_theme.dart';

/// The green bar with the location drop-down and "I am looking for..." search box.
/// It stays at the top of every screen except login and register, like the prototype.
class ClassifiedHeader extends StatefulWidget {
  const ClassifiedHeader({super.key, this.onSearchScreen = false});
  final bool onSearchScreen;

  @override
  State<ClassifiedHeader> createState() => _ClassifiedHeaderState();
}

class _ClassifiedHeaderState extends State<ClassifiedHeader> {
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
    final filters = context.watch<FiltersProvider>();
    final locations = context.watch<CatalogProvider>().locations;
    final selected = locations.contains(filters.location) ? filters.location : null;
    final top = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        color: AppColors.headerGreen,
        padding: EdgeInsets.fromLTRB(16, top + 14, 16, 16),
        child: Row(
          children: [
            Flexible(
              flex: 37,
              child: Container(
                height: 47,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String?>(
                    value: selected,
                    isExpanded: true,
                    icon: const Icon(Icons.keyboard_arrow_down,
                        size: 18, color: AppColors.headerHint),
                    style: AppText.body(size: 13, color: AppColors.headerHint),
                    dropdownColor: Colors.white,
                    items: [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text('All locations', overflow: TextOverflow.ellipsis),
                      ),
                      for (final l in locations)
                        DropdownMenuItem<String?>(
                          value: l,
                          child: Text(l, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (v) => context.read<FiltersProvider>().setLocation(v),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 9),
            Flexible(
              flex: 63,
              child: Container(
                height: 47,
                padding: const EdgeInsets.only(left: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        style: AppText.body(size: 14),
                        textInputAction: TextInputAction.search,
                        onChanged: (v) => context.read<FiltersProvider>().setQuery(v),
                        onSubmitted: (_) => _openSearch(context),
                        decoration: InputDecoration.collapsed(
                          hintText: 'I am looking for...',
                          hintStyle: AppText.body(size: 14, color: AppColors.headerHint),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _openSearch(context),
                      icon: const Icon(Icons.search, size: 22, color: Color(0xFF75858D)),
                      tooltip: 'Search',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openSearch(BuildContext context) {
    if (widget.onSearchScreen) return;
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SearchScreen()));
  }
}
