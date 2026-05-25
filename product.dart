class Product {
  final int id;
  final String name;
  final double price;
  final String imageUrl;
  final String category;
  final String description;
  bool isFavorite;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.category,
    required this.description,
    this.isFavorite = false,
  });

  // دالة تحويل البيانات القادمة من الـ API
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? 0,
      name: json['title'] ?? '',
      price: (json['price'] as num).toDouble(),
      imageUrl: (json['images'] != null && json['images'].isNotEmpty)
          ? json['images'][0]
          : 'https://via.placeholder.com/150',
      category: json['category'] ?? '',
      description: json['description'] ?? 'لا يوجد وصف متوفر لهذا المنتج.',
    );
  }
}
