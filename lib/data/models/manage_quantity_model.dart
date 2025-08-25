class ManageQuantityModel {
  final String id;
  final String productId;
  final String productName;
  final int quantity;
  final String userId;
  final int? minStock;
  final int? maxStock;
  final String? color;
  final String? colorCode;
  final String? category;
  final double? discountPercentage;
  final String? barcode;
  final String? shelf;

  ManageQuantityModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.userId,
    this.minStock,
    this.maxStock,
    this.color,
    this.colorCode,
    this.category,
    this.discountPercentage,
    this.barcode,
    this.shelf,
  });

  factory ManageQuantityModel.fromJson(Map<String, dynamic> json) {
    return ManageQuantityModel(
      id: json['_id'] as String,
      productId: json['productId']['_id'] as String,
      productName: json['productId']['name'] as String,
      quantity: json['quantity'] as int,
      userId: json['userId'] as String,
      minStock: json['minStock'] as int?,
      maxStock: json['maxStock'] as int?,
      color: json['color'] as String?,
      colorCode: json['colorCode'] as String?,
      category: json['category'] as String?,
      discountPercentage: (json['discountPercentage'] as num?)?.toDouble(),
      barcode: json['barcode'] as String?,
      shelf: json['shelf'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'productId': {
        '_id': productId,
        'name': productName,
      },
      'quantity': quantity,
      'userId': userId,
      'minStock': minStock,
      'maxStock': maxStock,
      'color': color,
      'colorCode': colorCode,
      'category': category,
      'discountPercentage': discountPercentage,
      'barcode': barcode,
      'shelf': shelf,
    };
  }
}
