class Product {
  final String id;
  final String name;
  final double price;
  final String imageUrl; // Use this property in code
  final String category;
  final String description;
  final int stock;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.category,
    required this.description,
    required this.stock,
  });

  factory Product.fromMap(Map<String, dynamic> map, String id) {
    // Map Firestore 'image' field to imageUrl
    String image = '';
    if (map['image'] != null && map['image'] is String) {
      image = map['image'] as String;
      if (image.contains('?')) image = image.split('?')[0];
      image = image.trim();
    }

    return Product(
      id: id,
      name: map['name']?.toString() ?? '',
      price: (map['price'] is num) ? (map['price'] as num).toDouble() : 0.0,
      imageUrl: image,
      category: map['category']?.toString() ?? 'All',
      description: map['description']?.toString() ?? '',
      stock: (map['stock'] is int) ? map['stock'] as int : 0,
    );
  }
}
