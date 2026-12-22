import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../providers/session_provider.dart';
import '../services/api_client.dart';
import '../services/order_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/campus_scaffold.dart';
import '../widgets/card_box.dart';
import '../widgets/labeled_field.dart';
import '../widgets/screen_head.dart';
import '../widgets/toast.dart';
import 'order_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _form = GlobalKey<FormState>();
  final _handover = TextEditingController();
  late final TextEditingController _phone;
  final _note = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _phone = TextEditingController(text: context.read<SessionProvider>().user?.phone ?? '');
  }

  @override
  void dispose() {
    _handover.dispose();
    _phone.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _place() async {
    if (!_form.currentState!.validate()) return;
    final cart = context.read<CartProvider>();
    final orders = context.read<OrderService>();
    final nav = Navigator.of(context);
    setState(() => _busy = true);
    try {
      final order = await orders.checkout(
        items: List.of(cart.items),
        meetingPoint: _handover.text.trim(),
        phone: _phone.text.trim(),
        note: _note.text.trim(),
      );
      cart.clear();
      nav.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => OrderSuccessScreen(order: order)),
        (r) => r.isFirst,
      );
    } on ApiException catch (e) {
      if (mounted) showToast(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    return CampusScaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(17, 17, 17, 24),
        children: [
          ScreenHead(
            title: 'Checkout',
            subtitle: 'Review your order',
            onBack: () => Navigator.of(context).pop(),
          ),
          Form(
            key: _form,
            child: CardBox(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Handover details', style: AppText.head()),
                  LabeledField(
                    label: 'Preferred campus meeting point',
                    controller: _handover,
                    hint: 'e.g. Main library entrance',
                    textInputAction: TextInputAction.next,
                    validator: (v) =>
                        (v ?? '').trim().length < 2 ? 'Enter a campus meeting point' : null,
                  ),
                  LabeledField(
                    label: 'Contact phone',
                    controller: _phone,
                    hint: '+256 7XX XXX XXX',
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    validator: (v) {
                      final digits = (v ?? '').replaceAll(RegExp(r'[^0-9]'), '');
                      return digits.length < 9 ? 'Enter a valid phone number' : null;
                    },
                  ),
                  LabeledField(
                    label: 'Note to seller (optional)',
                    controller: _note,
                    hint: "Let the seller know when you're available",
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ),
          CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Order summary', style: AppText.head()),
                const SizedBox(height: 12),
                for (final x in cart.items)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text('${x.product.name} × ${x.quantity}',
                              style: AppText.body(size: 11)),
                        ),
                        Text(formatMoney(x.lineTotal),
                            style: AppText.body(size: 12, weight: FontWeight.w700)),
                      ],
                    ),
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
          CardBox(
            color: const Color(0xFFFFF8EE),
            borderColor: const Color(0xFFF6E4CB),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Payment & safety',
                    style: AppText.body(size: 12, weight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(
                  'Confirm the item and payment arrangement directly with the seller. Never share your PIN or password.',
                  style: AppText.body(size: 10, color: AppColors.muted, height: 1.6),
                ),
              ],
            ),
          ),
          AppButton(
            label: 'Place order · ${formatMoney(cart.total)}',
            onPressed: cart.items.isEmpty ? null : _place,
            loading: _busy,
          ),
        ],
      ),
    );
  }
}
