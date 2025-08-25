// product_summary_model.dart
class ProductSummaryModel {
  final double totalCostPrice;
  final double totalRetailPrice;
  final double totalSalePrice;

  ProductSummaryModel({
    required this.totalCostPrice,
    required this.totalRetailPrice,
    required this.totalSalePrice,
  });

  factory ProductSummaryModel.fromJson(Map<String, dynamic> json) {
    return ProductSummaryModel(
      totalCostPrice: (json['totalCostPrice'] as num).toDouble(),
      totalRetailPrice: (json['totalRetailPrice'] as num).toDouble(),
      totalSalePrice: (json['totalSalePrice'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalCostPrice': totalCostPrice,
      'totalRetailPrice': totalRetailPrice,
      'totalSalePrice': totalSalePrice,
    };
  }
}
