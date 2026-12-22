import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/order.dart';
import '../providers/nav_provider.dart';
import '../services/api_client.dart';
import '../services/order_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/card_box.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/pill.dart';
import '../widgets/product_image.dart';
import '../widgets/screen_head.dart';
import '../widgets/state_views.dart';
import '../widgets/toast.dart';

class OrdersTab extends StatefulWidget {
  const OrdersTab({super.key});

  @override
  State<OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends State<OrdersTab> {
  List<Order> _orders = [];
  bool _loading = true;
  String? _error;
  bool _networkError = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent) setState(() => _loading = true);
    try {
      final list = await context.read<OrderService>().mine();
      if (!mounted) return;
      setState(() {
        _orders = list;
        _error = null;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _networkError = e.isNetwork;
        _loading = false;
      });
    }
  }

  Future<void> _cancel(Order o) async {
    final ok = await confirmDialog(
      context,
      title: 'Cancel order ${o.displayId}?',
      message: 'This removes the order. You can place a new one at any time.',
      confirmLabel: 'Cancel order',
    );
    if (!ok || !mounted) return;
    try {
      await context.read<OrderService>().cancel(o.id);
      if (!mounted) return;
      showToast(context, 'Order cancelled');
      _load(silent: true);
    } on ApiException catch (e) {
      if (mounted) showToast(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (_loading) {
      body = const LoadingView(message: 'Loading your orders...');
    } else if (_error != null) {
      body = ErrorView(message: _error!, isNetwork: _networkError, onRetry: _load);
    } else if (_orders.isEmpty) {
      body = EmptyView(
        emoji: '📦',
        title: 'No orders yet',
        message: 'Your purchases will appear here so you can keep track of them.',
        buttonLabel: 'Find something to buy',
        onPressed: () => context.read<NavProvider>().setTab(0),
      );
    } else {
      body = Column(children: [for (final o in _orders) _OrderCard(order: o, onCancel: () => _cancel(o))]);
    }

    return RefreshIndicator(
      color: AppColors.green,
      onRefresh: () => _load(silent: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(17, 17, 17, 24),
        children: [
          ScreenHead(
            title: 'My orders',
            trailing: (!_loading && _error == null && _orders.isNotEmpty)
                ? Pill('${_orders.length} orders')
                : null,
          ),
          body,
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.onCancel});
  final Order order;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final o = order;
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(o.displayId, style: AppText.body(size: 12, weight: FontWeight.w700)),
              Pill(o.status, kind: PillKind.orange),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 10),
            child: Text('${o.prettyDate} · ${o.items.length} item type(s)',
                style: AppText.body(size: 10, color: AppColors.muted)),
          ),
          for (final x in o.items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 43,
                    height: 43,
                    child: ProductImage(
                      url: x.imageUrl,
                      categoryName: null,
                      radius: BorderRadius.circular(9),
                      emojiSize: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text('${x.name} × ${x.quantity}', style: AppText.body(size: 11)),
                  ),
                  Text(formatMoney(x.lineTotal),
                      style: AppText.body(size: 11, weight: FontWeight.w700)),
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
              Text('Total', style: AppText.body(size: 11, color: AppColors.muted)),
              Text(formatMoney(o.total),
                  style: AppText.head(size: 15, color: AppColors.green, letterSpacing: 0)),
            ],
          ),
          const SizedBox(height: 8),
          Text('Handover: ${o.meetingPoint}',
              style: AppText.body(size: 10, color: AppColors.muted)),
          if (o.isPending) ...[
            const SizedBox(height: 12),
            AppButton(label: 'Cancel order', kind: AppButtonKind.danger, onPressed: onCancel),
          ],
        ],
      ),
    );
  }
}
