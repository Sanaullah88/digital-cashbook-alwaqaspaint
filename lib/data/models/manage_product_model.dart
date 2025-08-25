class Product {
  final String id;
  final String name;
  final double costPrice;
  final double retailPrice;
  final double discountPercentage;
  final String category;

  Product({
    required this.id,
    required this.name,
    required this.costPrice,
    required this.retailPrice,
    required this.discountPercentage,
    required this.category,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['_id'],
      name: json['name'],
      costPrice: (json['costPrice'] as num).toDouble(),
      retailPrice: (json['retailPrice'] as num).toDouble(),
      discountPercentage: (json['discountPercentage'] as num).toDouble(),
      category: json['category'],
    );
  }
}
