// lib/models/item_summary_model.dart
class ItemSummaryModel {
  final int totalQuantity;
  final double totalCostPrice;
  final double totalRetailPrice;
  final double totalSalePrice;

  ItemSummaryModel({
    required this.totalQuantity,
    required this.totalCostPrice,
    required this.totalRetailPrice,
    required this.totalSalePrice,
  });

  factory ItemSummaryModel.fromJson(Map<String, dynamic> json) {
    return ItemSummaryModel(
      totalQuantity: json['totalQuantity'] as int,
      totalCostPrice: (json['totalCostPrice'] as num).toDouble(),
      totalRetailPrice: (json['totalRetailPrice'] as num).toDouble(),
      totalSalePrice: (json['totalSalePrice'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalQuantity': totalQuantity,
      'totalCostPrice': totalCostPrice,
      'totalRetailPrice': totalRetailPrice,
      'totalSalePrice': totalSalePrice,
    };
  }
}
