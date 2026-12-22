import 'package:flutter/material.dart';

import '../models/product.dart';
import 'product_card.dart';

/// Two-column grid with a 14px column gap and 17px row gap.
/// Image height follows the prototype: clamp(225, 59vw, 285).
class ProductGrid extends StatelessWidget {
  const ProductGrid({super.key, required this.products, this.footerBuilder});
  final List<Product> products;

  /// Optional widget shown under each card (e.g. Edit / Delete buttons).
  final Widget Function(Product product)? footerBuilder;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final imageHeight = (width * 0.59).clamp(225.0, 285.0);

    Widget cell(Product p) {
      final card = ProductCard(product: p, imageHeight: imageHeight);
      if (footerBuilder == null) return card;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [card, const SizedBox(height: 8), footerBuilder!(p)],
      );
    }

    final rows = <Widget>[];
    for (var i = 0; i < products.length; i += 2) {
      final left = products[i];
      final right = i + 1 < products.length ? products[i + 1] : null;
      final children = <Widget>[
        Expanded(child: cell(left)),
        const SizedBox(width: 14),
        Expanded(child: right == null ? const SizedBox.shrink() : cell(right)),
      ];
      final row = footerBuilder == null
          ? IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
            )
          : Row(crossAxisAlignment: CrossAxisAlignment.start, children: children);
      rows.add(Padding(
        padding: EdgeInsets.only(bottom: i + 2 < products.length ? 17 : 0),
        child: row,
      ));
    }
    return Column(children: rows);
  }
}
