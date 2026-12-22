import '../models/category.dart';
import '../models/product.dart';
import 'api_client.dart';

class ProductService {
  ProductService(this.api);
  final ApiClient api;

  Future<List<Product>> fetchProducts() async {
    final data = await api.get('/products') as List;
    return data.whereType<Map<String, dynamic>>().map(Product.fromJson).toList();
  }

  Future<List<ProductCategory>> fetchCategories() async {
    final data = await api.get('/categories') as List;
    return data.whereType<Map<String, dynamic>>().map(ProductCategory.fromJson).toList();
  }

  Future<Product> create(ProductInput input) async => Product.fromJson(
        await api.post('/products', body: input.toJson()) as Map<String, dynamic>,
      );

  Future<Product> update(int id, ProductInput input) async => Product.fromJson(
        await api.put('/products/$id', body: input.toJson()) as Map<String, dynamic>,
      );

  Future<void> delete(int id) async {
    await api.delete('/products/$id');
  }
}
