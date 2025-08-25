class ManageQuantityAlertModel {
  final String operation;
  final int amount;

  ManageQuantityAlertModel({
    required this.operation,
    required this.amount,
  });

  Map<String, dynamic> toJson() {
    return {
      'operation': operation,
      'amount': amount,
    };
  }
}
