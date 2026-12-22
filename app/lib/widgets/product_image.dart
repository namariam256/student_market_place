import 'package:flutter/material.dart';

import '../models/category.dart';
import '../theme/app_theme.dart';

/// Network photo with a friendly placeholder when the listing has no image.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.url,
    required this.categoryName,
    this.height,
    this.width,
    this.radius = BorderRadius.zero,
    this.background = AppColors.imageBg,
    this.emojiSize = 40,
  });

  final String? url;
  final String? categoryName;
  final double? height;
  final double? width;
  final BorderRadius radius;
  final Color background;
  final double emojiSize;

  @override
  Widget build(BuildContext context) {
    Widget placeholder() => Center(
          child: Text(ProductCategory.emojiFor(categoryName),
              style: TextStyle(fontSize: emojiSize)),
        );
    return ClipRRect(
      borderRadius: radius,
      child: Container(
        height: height,
        width: width ?? double.infinity,
        color: background,
        child: url == null
            ? placeholder()
            : Image.network(
                url!,
                fit: BoxFit.cover,
                loadingBuilder: (c, child, p) => p == null ? child : placeholder(),
                errorBuilder: (c, e, s) => placeholder(),
              ),
      ),
    );
  }
}
