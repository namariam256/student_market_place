import 'json_utils.dart';

class OrderItem {
  final int productId;
  final String name;
  final int quantity;
  final double unitPrice;
  final String? imageUrl;

  const OrderItem({
    required this.productId,
    required this.name,
    required this.quantity,
    required this.unitPrice,
    this.imageUrl,
  });

  factory OrderItem.fromJson(Map<String, dynamic> j) => OrderItem(
        productId: asInt(j['product_id']),
        name: asNullableString(j['name']) ?? 'Item',
        quantity: asInt(j['quantity'], 1),
        unitPrice: asDouble(j['unit_price']),
        imageUrl: asNullableString(j['image_url']),
      );

  double get lineTotal => unitPrice * quantity;
}

class Order {
  final int id;
  final String date;
  final double total;
  final String status;
  final String meetingPoint;
  final String phone;
  final String? note;
  final List<OrderItem> items;

  const Order({
    required this.id,
    required this.date,
    required this.total,
    required this.status,
    required this.meetingPoint,
    required this.phone,
    this.note,
    required this.items,
  });

  factory Order.fromJson(Map<String, dynamic> j) => Order(
        id: asInt(j['order_id'] ?? j['id']),
        date: asNullableString(j['order_date']) ?? '',
        total: asDouble(j['total_amount']),
        status: asNullableString(j['status']) ?? 'Pending confirmation',
        meetingPoint: asNullableString(j['meeting_point']) ?? '-',
        phone: asNullableString(j['phone']) ?? '',
        note: asNullableString(j['note']),
        items: ((j['items'] as List?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(OrderItem.fromJson)
            .toList(),
      );

  String get displayId => 'CM${id.toString().padLeft(6, '0')}';
  bool get isPending => status.toLowerCase().startsWith('pending');

  /// "2026-11-15" -> "15/11/2026".
  String get prettyDate {
    final d = DateTime.tryParse(date);
    if (d == null) return date;
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }
}
