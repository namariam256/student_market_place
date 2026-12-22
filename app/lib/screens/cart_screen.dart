import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../providers/nav_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/campus_scaffold.dart';
import '../widgets/card_box.dart';
import '../widgets/product_image.dart';
import '../widgets/qty_control.dart';
import '../widgets/screen_head.dart';
import '../widgets/state_views.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    if (cart.items.isEmpty) {
      return CampusScaffold(
        body: ListView(
          padding: const EdgeInsets.fromLTRB(17, 17, 17, 24),
          children: [
            ScreenHead(title: 'Your cart', onBack: () => Navigator.of(context).pop()),
            EmptyView(
              emoji: '🛒',
              title: 'Your cart is waiting',
              message: 'Find something useful for campus and add it here.',
              buttonLabel: 'Explore products',
              onPressed: () {
                context.read<NavProvider>().setTab(0);
                Navigator.of(context).popUntil((r) => r.isFirst);
              },
            ),
          ],
        ),
      );
    }

    return CampusScaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(17, 17, 17, 24),
        children: [
          ScreenHead(
            title: 'Your cart',
            subtitle: '${cart.items.length} item type(s)',
            onBack: () => Navigator.of(context).pop(),
          ),
          for (final x in cart.items)
            CardBox(
              child: Row(
                children: [
                  SizedBox(
                    width: 75,
                    height: 75,
                    child: ProductImage(
                      url: x.product.imageUrl,
                      categoryName: x.product.categoryName,
                      radius: BorderRadius.circular(12),
                      emojiSize: 28,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(x.product.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body(size: 12, weight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text(formatMoney(x.product.price),
                            style: AppText.head(size: 15, color: AppColors.green, letterSpacing: 0)),
                        const SizedBox(height: 7),
                        QtyControl(
                          value: x.quantity,
                          onMinus: () => cart.changeQty(x.product.id, -1),
                          onPlus: () => cart.changeQty(x.product.id, 1),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => cart.remove(x.product.id),
                    child: Padding(
                      padding: const EdgeInsets.all(5),
                      child: Text('Remove',
                          style: AppText.body(
                              size: 12, weight: FontWeight.w800, color: AppColors.green)),
                    ),
                  ),
                ],
              ),
            ),
          CardBox(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Subtotal', style: AppText.body(size: 11, color: AppColors.muted)),
                    Text(formatMoney(cart.total), style: AppText.body(size: 16, weight: FontWeight.w700)),
                  ],
                ),
                const SizedBox(height: 9),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Delivery / handover',
                        style: AppText.body(size: 11, color: AppColors.muted)),
                    Text('Arrange with seller',
                        style: AppText.body(size: 16, weight: FontWeight.w700)),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 13),
                  child: Divider(height: 1, thickness: 1, color: AppColors.line),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total', style: AppText.body(size: 16, weight: FontWeight.w700)),
                    Text(formatMoney(cart.total),
                        style: AppText.head(size: 15, color: AppColors.green, letterSpacing: 0)),
                  ],
                ),
              ],
            ),
          ),
          AppButton(
            label: 'Continue to checkout →',
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const CheckoutScreen())),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text('No online payment is processed in this app.',
                textAlign: TextAlign.center,
                style: AppText.body(size: 10, color: AppColors.muted)),
          ),
        ],
      ),
    );
  }
}
