import 'json_utils.dart';

class Product {
  final int id;
  final String name;
  final double price;
  final int categoryId;
  final String? categoryName;
  final int sellerId;
  final String? sellerName;
  final String condition;
  final String location;
  final String description;
  final String? imageUrl;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.categoryId,
    this.categoryName,
    required this.sellerId,
    this.sellerName,
    this.condition = 'Used',
    this.location = 'Campus',
    this.description = '',
    this.imageUrl,
  });

  factory Product.fromJson(Map<String, dynamic> j) => Product(
        id: asInt(j['product_id'] ?? j['id']),
        name: asNullableString(j['name']) ?? 'Untitled',
        price: asDouble(j['price']),
        categoryId: asInt(j['category_id']),
        categoryName: asNullableString(j['category_name']),
        sellerId: asInt(j['seller_id']),
        sellerName: asNullableString(j['seller_name']),
        condition: asNullableString(j['item_condition']) ?? 'Used',
        location: asNullableString(j['location']) ?? 'Campus',
        description: asNullableString(j['description']) ?? '',
        imageUrl: asNullableString(j['image_url']),
      );
}

/// What the Sell / Edit form sends to the backend.
class ProductInput {
  final String name;
  final double price;
  final int categoryId;
  final String condition;
  final String location;
  final String description;
  final String? imageUrl;

  const ProductInput({
    required this.name,
    required this.price,
    required this.categoryId,
    required this.condition,
    required this.location,
    required this.description,
    this.imageUrl,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'price': price,
        'category_id': categoryId,
        'item_condition': condition,
        'location': location,
        'description': description,
        'image_url': imageUrl,
      };
}
