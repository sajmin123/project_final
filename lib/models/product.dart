class Product {
  final String id;
  final String title;
  final double price;
  final String imageUrl;
  final DateTime createdAt;
  final String description;

  Product({
    required this.id,
    required this.title,
    required this.price,
    required this.imageUrl,
    required this.createdAt,
    String? description,
  }) : description = description ?? 'Freshly brewed premium coffee';

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as String,
      title: map['title'] as String,
      price: (map['price'] as num).toDouble(),
      imageUrl: map['image_url'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toInsertMap() {
    return {
      'title': title,
      'price': price,
      'image_url': imageUrl,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toUpdateMap() {
    return {
      'title': title,
      'price': price,
      'image_url': imageUrl,
    };
  }
}
