import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/catalog_provider.dart';
import '../providers/saved_provider.dart';
import '../providers/session_provider.dart';
import '../services/api_client.dart';
import '../services/product_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/avatar.dart';
import '../widgets/campus_scaffold.dart';
import '../widgets/card_box.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/pill.dart';
import '../widgets/product_image.dart';
import '../widgets/qty_control.dart';
import '../widgets/screen_head.dart';
import '../widgets/toast.dart';
import 'cart_screen.dart';
import 'checkout_screen.dart';
import 'edit_listing_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.productId, required this.initial});
  final int productId;
  final Product initial;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _qty = 1;
  bool _deleting = false;

  Future<void> _delete(Product p) async {
    final ok = await confirmDialog(
      context,
      title: 'Delete this listing?',
      message: '"${p.name}" will be removed from the marketplace.',
      confirmLabel: 'Delete',
    );
    if (!ok || !mounted) return;
    final service = context.read<ProductService>();
    final catalog = context.read<CatalogProvider>();
    final nav = Navigator.of(context);
    final messenger = context;
    setState(() => _deleting = true);
    try {
      await service.delete(p.id);
      await catalog.load(silent: true);
      if (!mounted) return;
      showToast(messenger, 'Listing deleted');
      nav.pop();
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _deleting = false);
        showToast(context, e.message);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final p = catalog.byId(widget.productId) ?? widget.initial;
    final saved = context.watch<SavedProvider>().isSaved(p.id);
    final cartCount = context.watch<CartProvider>().count;
    final isMine = context.watch<SessionProvider>().user?.id == p.sellerId;
    final seller = p.sellerName ?? 'Campus student';

    return CampusScaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(17, 17, 17, 30),
        children: [
          ScreenHead(
            title: 'Product details',
            subtitle: 'Student marketplace listing',
            spread: true,
            onBack: () => Navigator.of(context).pop(),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconSquare(
                  icon: Icons.shopping_cart_outlined,
                  badge: cartCount,
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => const CartScreen())),
                ),
                const SizedBox(width: 8),
                IconSquare(
                  icon: saved ? Icons.favorite : Icons.favorite_border,
                  color: saved ? AppColors.heartOn : AppColors.ink,
                  onTap: () {
                    final now = context.read<SavedProvider>().toggle(p.id);
                    showToast(context, now ? 'Saved for later' : 'Removed from saved items');
                  },
                ),
              ],
            ),
          ),
          ProductImage(
            url: p.imageUrl,
            categoryName: p.categoryName,
            height: 245,
            radius: BorderRadius.circular(19),
            background: AppColors.detailImageBg,
            emojiSize: 64,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              TagLabel(p.categoryName ?? 'Marketplace'),
              const SizedBox(width: 10),
              Pill(p.condition, kind: PillKind.green),
            ],
          ),
          const SizedBox(height: 11),
          Text(p.name, style: AppText.head(size: 22, letterSpacing: -1)),
          const SizedBox(height: 5),
          Text(formatMoney(p.price),
              style: AppText.head(size: 22, color: AppColors.green, letterSpacing: 0)),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Text('⌖ ${p.location}　·　Listed by $seller',
                style: AppText.body(size: 11, color: AppColors.muted)),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 13),
            child: Divider(height: 1, thickness: 1, color: AppColors.line),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text('About this item', style: AppText.head()),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              p.description.isEmpty
                  ? 'A listing from the student community. Contact the seller to confirm details and arrange a safe exchange.'
                  : p.description,
              style: AppText.body(size: 12, color: AppColors.muted, height: 1.7),
            ),
          ),
          CardBox(
            child: Row(
              children: [
                Avatar(name: seller),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(seller, style: AppText.body(size: 12, weight: FontWeight.w700)),
                      Text('Campus community member',
                          style: AppText.body(size: 10, color: AppColors.muted)),
                    ],
                  ),
                ),
                const Pill('Student seller', kind: PillKind.green),
              ],
            ),
          ),
          if (isMine) ...[
            CardBox(
              color: const Color(0xFFFFF8EE),
              borderColor: const Color(0xFFF6E4CB),
              child: Text('This is your listing. You can edit or delete it below.',
                  style: AppText.body(size: 11, color: AppColors.muted, height: 1.6)),
            ),
            AppButton(
              label: 'Edit listing',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => EditListingScreen(product: p)),
              ),
            ),
            const SizedBox(height: 9),
            AppButton(
              label: 'Delete listing',
              kind: AppButtonKind.danger,
              loading: _deleting,
              onPressed: () => _delete(p),
            ),
          ] else ...[
            CardBox(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Quantity', style: AppText.body(size: 12, weight: FontWeight.w700)),
                  QtyControl(
                    value: _qty,
                    onMinus: () => setState(() => _qty = _qty > 1 ? _qty - 1 : 1),
                    onPlus: () => setState(() => _qty++),
                  ),
                ],
              ),
            ),
            AppButton(
              label: 'Add to cart · ${formatMoney(p.price * _qty)}',
              onPressed: () {
                context.read<CartProvider>().add(p, _qty);
                showToast(context, 'Added to your cart');
              },
            ),
            const SizedBox(height: 9),
            AppButton(
              label: 'Buy now',
              kind: AppButtonKind.secondary,
              onPressed: () {
                context.read<CartProvider>().buyNow(p, _qty);
                Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => const CheckoutScreen()));
              },
            ),
          ],
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text('Agree on a safe campus handover with the seller.',
                textAlign: TextAlign.center,
                style: AppText.body(size: 10, color: AppColors.muted)),
          ),
        ],
      ),
    );
  }
}
