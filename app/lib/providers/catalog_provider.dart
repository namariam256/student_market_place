import 'package:flutter/foundation.dart';

import '../models/category.dart';
import '../models/product.dart';
import '../services/api_client.dart';
import '../services/product_service.dart';

enum LoadState { idle, loading, loaded, error }

/// Products and categories fetched from the backend (no hard-coded data).
class CatalogProvider extends ChangeNotifier {
  CatalogProvider(this.service);
  final ProductService service;

  List<Product> products = [];
  List<ProductCategory> categories = [];
  LoadState state = LoadState.idle;
  String? error;
  bool errorIsNetwork = false;

  Future<void> load({bool silent = false}) async {
    if (!silent || products.isEmpty) {
      state = LoadState.loading;
      error = null;
      notifyListeners();
    }
    try {
      final results = await Future.wait([
        service.fetchProducts(),
        service.fetchCategories(),
      ]);
      products = results[0] as List<Product>;
      categories = results[1] as List<ProductCategory>;
      state = LoadState.loaded;
      error = null;
    } on ApiException catch (e) {
      error = e.message;
      errorIsNetwork = e.isNetwork;
      state = LoadState.error;
    } catch (_) {
      error = 'Something went wrong while loading. Please try again.';
      errorIsNetwork = false;
      state = LoadState.error;
    }
    notifyListeners();
  }

  Product? byId(int id) {
    for (final p in products) {
      if (p.id == id) return p;
    }
    return null;
  }

  void clear() {
    products = [];
    categories = [];
    state = LoadState.idle;
    error = null;
    notifyListeners();
  }

  /// Distinct pickup locations used by the header drop-down.
  List<String> get locations {
    final set = <String>{};
    for (final p in products) {
      if (p.location.trim().isNotEmpty) set.add(p.location.trim());
    }
    final list = set.toList()..sort();
    return list;
  }

  List<Product> filtered({String query = '', int? categoryId, String? location}) {
    final q = query.trim().toLowerCase();
    return products.where((p) {
      if (categoryId != null && p.categoryId != categoryId) return false;
      if (location != null && p.location.trim() != location) return false;
      if (q.isNotEmpty) {
        final hay = '${p.name} ${p.categoryName ?? ''}'.toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();
  }
}
