import 'package:flutter/material.dart';

import '../widgets/campus_scaffold.dart';
import '../widgets/listing_form.dart';

/// "Sell an item" opened as its own page (from My listings).
class SellListingScreen extends StatelessWidget {
  const SellListingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CampusScaffold(
      body: ListingForm(
        onBack: () => Navigator.of(context).pop(),
        onSaved: () => Navigator.of(context).pop(),
      ),
    );
  }
}
