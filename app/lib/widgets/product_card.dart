import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/saved_provider.dart';
import '../screens/product_detail_screen.dart';
import '../theme/app_theme.dart';
import 'product_image.dart';
import 'toast.dart';

/// One listing in the two-column grid (prototype `.product`).
class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, required this.imageHeight});
  final Product product;
  final double imageHeight;

  @override
  Widget build(BuildContext context) {
    final saved = context.watch<SavedProvider>().isSaved(product.id);
    final p = product;
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ProductDetailScreen(productId: p.id, initial: p)),
      ),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ProductImage(
                  url: p.imageUrl,
                  categoryName: p.categoryName,
                  height: imageHeight,
                  radius: const BorderRadius.vertical(top: Radius.circular(11)),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () {
                      final nowSaved = context.read<SavedProvider>().toggle(p.id);
                      showToast(context, nowSaved ? 'Saved for later' : 'Removed from saved items');
                    },
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(240),
                        shape: BoxShape.circle,
                        boxShadow: const [
                          BoxShadow(color: Color(0x1A000000), blurRadius: 4, offset: Offset(0, 1)),
                        ],
                      ),
                      child: Icon(
                        saved ? Icons.favorite : Icons.favorite_border,
                        size: 17,
                        color: saved ? AppColors.heartOn : AppColors.heartOff,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(formatMoney(p.price, prefix: 'USh'),
                      style: AppText.body(
                          size: 16, weight: FontWeight.w800, color: AppColors.priceGreen)),
                  const SizedBox(height: 10),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 36),
                    child: Text(
                      p.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(size: 14, weight: FontWeight.w500, height: 1.3),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('📍 ${p.location}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(size: 12, color: AppColors.metaText, height: 1.4)),
                  const SizedBox(height: 9),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.chipBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(p.condition,
                        style: AppText.body(size: 11, color: AppColors.chipText)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
