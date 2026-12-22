import '../models/cart_item.dart';
import '../models/order.dart';
import 'api_client.dart';

class OrderService {
  OrderService(this.api);
  final ApiClient api;

  Future<List<Order>> mine() async {
    final data = await api.get('/orders/mine') as List;
    return data.whereType<Map<String, dynamic>>().map(Order.fromJson).toList();
  }

  Future<Order> checkout({
    required List<CartItem> items,
    required String meetingPoint,
    required String phone,
    String? note,
  }) async {
    final data = await api.post('/orders/checkout', body: {
      'items': items
          .map((i) => {'product_id': i.product.id, 'quantity': i.quantity})
          .toList(),
      'meeting_point': meetingPoint,
      'phone': phone,
      'note': (note == null || note.isEmpty) ? null : note,
    }) as Map<String, dynamic>;
    return Order.fromJson(data);
  }

  Future<void> cancel(int orderId) async {
    await api.delete('/orders/$orderId');
  }
}
