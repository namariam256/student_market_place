import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> items = [];

  int get count => items.fold(0, (s, i) => s + i.quantity);
  double get total => items.fold(0, (s, i) => s + i.lineTotal);

  void add(Product p, int qty) {
    final i = items.indexWhere((x) => x.product.id == p.id);
    if (i >= 0) {
      items[i].quantity += qty;
    } else {
      items.add(CartItem(p, qty));
    }
    notifyListeners();
  }

  /// Replaces the whole cart with one item ("Buy now").
  void buyNow(Product p, int qty) {
    items
      ..clear()
      ..add(CartItem(p, qty));
    notifyListeners();
  }

  void changeQty(int productId, int delta) {
    final i = items.indexWhere((x) => x.product.id == productId);
    if (i < 0) return;
    items[i].quantity += delta;
    if (items[i].quantity < 1) items.removeAt(i);
    notifyListeners();
  }

  void remove(int productId) {
    items.removeWhere((x) => x.product.id == productId);
    notifyListeners();
  }

  void clear() {
    items.clear();
    notifyListeners();
  }
}
