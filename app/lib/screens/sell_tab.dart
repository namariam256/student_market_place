import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/nav_provider.dart';
import '../widgets/listing_form.dart';

class SellTab extends StatelessWidget {
  const SellTab({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = context.read<NavProvider>();
    return ListingForm(
      onBack: () => nav.setTab(0),
      onSaved: () => nav.setTab(0),
    );
  }
}
