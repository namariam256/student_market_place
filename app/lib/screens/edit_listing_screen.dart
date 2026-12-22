import 'package:flutter/material.dart';

import '../models/product.dart';
import '../widgets/campus_scaffold.dart';
import '../widgets/listing_form.dart';

class EditListingScreen extends StatelessWidget {
  const EditListingScreen({super.key, required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    return CampusScaffold(
      body: ListingForm(
        existing: product,
        onBack: () => Navigator.of(context).pop(),
        onSaved: () => Navigator.of(context).pop(),
      ),
    );
  }
}
