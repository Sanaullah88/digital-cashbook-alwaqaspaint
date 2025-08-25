class ManageItemModel {
  final String id;
  final Product product;
  final int quantity;
  final String? barcode;
  final String? shelf;
  final int minStock;
  final int maxStock;
  final String userId;
  final String color;
  final String colorCode;
  final String category;
  final double discountPercentage;

  ManageItemModel({
    required this.id,
    required this.product,
    required this.quantity,
    this.barcode,
    this.shelf,
    required this.minStock,
    required this.maxStock,
    required this.userId,
    required this.color,
    required this.colorCode,
    required this.category,
    required this.discountPercentage,
  });

  factory ManageItemModel.fromJson(Map<String, dynamic> json) {
    return ManageItemModel(
      id: json['_id'],
      product: Product.fromJson(json['productId']),
      quantity: json['quantity'],
      barcode: json['barcode'],
      shelf: json['shelf'],
      minStock: json['minStock'],
      maxStock: json['maxStock'],
      userId: json['userId'],
      color: json['color'],
      colorCode: json['colorCode'],
      category: json['category'],
      discountPercentage: json['discountPercentage'].toDouble(),
    );
  }
}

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
      costPrice: json['costPrice'].toDouble(),
      retailPrice: json['retailPrice'].toDouble(),
      discountPercentage: json['discountPercentage'].toDouble(),
      category: json['category'],
    );
  }
}
