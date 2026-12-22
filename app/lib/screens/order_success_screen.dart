import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/order.dart';
import '../providers/nav_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/campus_scaffold.dart';
import '../widgets/card_box.dart';
import '../widgets/pill.dart';

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key, required this.order});
  final Order order;

  void _goTo(BuildContext context, int tab) {
    context.read<NavProvider>().setTab(tab);
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final o = order;
    return CampusScaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(17, 17, 17, 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 55, 20, 20),
            child: Column(
              children: [
                Container(
                  width: 82,
                  height: 82,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.pillGreenBg,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, size: 40, color: AppColors.green),
                ),
                const SizedBox(height: 20),
                const Pill('ORDER CREATED', kind: PillKind.green),
                const SizedBox(height: 12),
                Text("You're all set!", style: AppText.head(size: 25, letterSpacing: -1)),
                const SizedBox(height: 5),
                Text.rich(
                  TextSpan(
                    style: AppText.body(size: 12, color: AppColors.muted, height: 1.6),
                    children: [
                      const TextSpan(text: 'Your order '),
                      TextSpan(
                          text: o.displayId,
                          style: AppText.body(size: 12, weight: FontWeight.w700, color: AppColors.ink)),
                      const TextSpan(
                          text: ' has been recorded. Coordinate the handover with the seller.'),
                    ],
                  ),
                  textAlign: TextAlign.center,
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
                    Text('Order total', style: AppText.body(size: 11, color: AppColors.muted)),
                    Text(formatMoney(o.total),
                        style: AppText.head(size: 15, color: AppColors.green, letterSpacing: 0)),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Meeting point', style: AppText.body(size: 11, color: AppColors.muted)),
                    Flexible(
                      child: Text(o.meetingPoint,
                          textAlign: TextAlign.right,
                          style: AppText.body(size: 12, weight: FontWeight.w700)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Status', style: AppText.body(size: 11, color: AppColors.muted)),
                    Pill(o.status, kind: PillKind.orange),
                  ],
                ),
              ],
            ),
          ),
          AppButton(label: 'View my orders', onPressed: () => _goTo(context, 3)),
          const SizedBox(height: 9),
          AppButton(
            label: 'Continue shopping',
            kind: AppButtonKind.secondary,
            onPressed: () => _goTo(context, 0),
          ),
        ],
      ),
    );
  }
}
