import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/catalog_provider.dart';
import '../services/api_client.dart';
import '../services/product_service.dart';
import '../theme/app_theme.dart';
import 'app_button.dart';
import 'card_box.dart';
import 'labeled_field.dart';
import 'screen_head.dart';
import 'toast.dart';

/// "Sell an item" form. With [existing] it becomes "Edit listing".
class ListingForm extends StatefulWidget {
  const ListingForm({
    super.key,
    this.existing,
    required this.onBack,
    required this.onSaved,
  });

  final Product? existing;
  final VoidCallback onBack;
  final VoidCallback onSaved;

  @override
  State<ListingForm> createState() => _ListingFormState();
}

class _ListingFormState extends State<ListingForm> {
  static const _conditions = ['Like new', 'Very good', 'Good', 'Fair', 'New'];

  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _location;
  late final TextEditingController _description;
  late final TextEditingController _imageUrl;
  int? _categoryId;
  late String _condition;
  bool _busy = false;

  bool get _editing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    _name = TextEditingController(text: p?.name ?? '');
    _price = TextEditingController(text: p == null ? '' : p.price.round().toString());
    _location = TextEditingController(text: p?.location ?? '');
    _description = TextEditingController(text: p?.description ?? '');
    _imageUrl = TextEditingController(text: p?.imageUrl ?? '');
    _categoryId = p?.categoryId;
    _condition = p?.condition ?? 'Like new';
  }

  @override
  void dispose() {
    for (final c in [_name, _price, _location, _description, _imageUrl]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final service = context.read<ProductService>();
    final catalog = context.read<CatalogProvider>();
    final input = ProductInput(
      name: _name.text.trim(),
      price: double.parse(_price.text.trim()),
      categoryId: _categoryId!,
      condition: _condition,
      location: _location.text.trim().isEmpty ? 'Campus' : _location.text.trim(),
      description: _description.text.trim(),
      imageUrl: _imageUrl.text.trim().isEmpty ? null : _imageUrl.text.trim(),
    );
    setState(() => _busy = true);
    try {
      if (_editing) {
        await service.update(widget.existing!.id, input);
      } else {
        await service.create(input);
      }
      await catalog.load(silent: true);
      if (!mounted) return;
      showToast(context, _editing ? 'Listing updated' : 'Your listing is published');
      widget.onSaved();
    } on ApiException catch (e) {
      if (mounted) showToast(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final categories = catalog.categories;
    final conditions = _conditions.contains(_condition) ? _conditions : [..._conditions, _condition];
    final categoryValue =
        categories.any((c) => c.id == _categoryId) ? _categoryId : null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(17, 17, 17, 24),
      children: [
        ScreenHead(
          title: _editing ? 'Edit listing' : 'Sell an item',
          subtitle: _editing ? 'Update your listing' : 'List it for the campus community',
          onBack: widget.onBack,
        ),
        Form(
          key: _form,
          child: CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomPaint(
                  painter: _DashedBoxPainter(),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        const Text('📷', style: TextStyle(fontSize: 30)),
                        const SizedBox(height: 4),
                        Text('Add a product photo',
                            style: AppText.body(size: 12, weight: FontWeight.w700)),
                        const SizedBox(height: 5),
                        Text('Paste a link to a photo of your item (optional).',
                            textAlign: TextAlign.center,
                            style: AppText.body(size: 10, color: AppColors.muted)),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _imageUrl,
                          keyboardType: TextInputType.url,
                          style: AppText.body(size: 12),
                          decoration: fieldDecoration(hint: 'https://...'),
                          validator: (v) {
                            final t = (v ?? '').trim();
                            if (t.isEmpty) return null;
                            return t.startsWith('http://') || t.startsWith('https://')
                                ? null
                                : 'Link must start with http:// or https://';
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                LabeledField(
                  label: 'Product name *',
                  controller: _name,
                  hint: 'e.g. HP EliteBook laptop',
                  textInputAction: TextInputAction.next,
                  validator: (v) =>
                      (v ?? '').trim().length < 2 ? 'Enter a product name' : null,
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: LabeledField(
                        label: 'Price (UGX) *',
                        controller: _price,
                        hint: '250000',
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        validator: (v) {
                          final n = int.tryParse((v ?? '').trim());
                          return (n == null || n < 1) ? 'Enter a valid price' : null;
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: LabeledDropdown<int>(
                        label: 'Category *',
                        value: categoryValue,
                        hint: categories.isEmpty ? 'Loading...' : 'Select',
                        items: [
                          for (final c in categories)
                            DropdownMenuItem(value: c.id, child: Text(c.name, overflow: TextOverflow.ellipsis)),
                        ],
                        onChanged: (v) => setState(() => _categoryId = v),
                        validator: (v) => v == null ? 'Choose one' : null,
                      ),
                    ),
                  ],
                ),
                LabeledDropdown<String>(
                  label: 'Condition',
                  value: _condition,
                  items: [for (final c in conditions) DropdownMenuItem(value: c, child: Text(c))],
                  onChanged: (v) => setState(() => _condition = v ?? _condition),
                ),
                LabeledField(
                  label: 'Pickup location',
                  controller: _location,
                  hint: 'e.g. Main campus, Block A',
                  textInputAction: TextInputAction.next,
                ),
                LabeledField(
                  label: 'Description',
                  controller: _description,
                  hint: 'Describe the item honestly...',
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                AppButton(
                  label: _editing ? 'Save changes' : 'Publish listing',
                  onPressed: _submit,
                  loading: _busy,
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            'By listing, you agree to provide accurate product details and communicate respectfully with buyers.',
            textAlign: TextAlign.center,
            style: AppText.body(size: 10, color: AppColors.muted, height: 1.6),
          ),
        ),
      ],
    );
  }
}

/// Mint box with a dashed green outline (the photo drop zone in the prototype).
class _DashedBoxPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(14));
    canvas.drawRRect(rrect, Paint()..color = const Color(0xFFEDF6F0));
    final stroke = Paint()
      ..color = const Color(0xFF9DC8AD)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()..addRRect(rrect.deflate(0.5));
    for (final PathMetric m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + 5), stroke);
        d += 9;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
