class Customer {
  final String id;
  final String name;
  final String? phone;
  final String? address;
  final double? balance;
  final String createdAt;

  Customer({
    required this.id,
    required this.name,
    this.phone,
    this.address,
    this.balance,
    required this.createdAt,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      phone: json['phone'],
      address: json['address'],
      balance: (json['balance'] != null) ? (json['balance'] as num).toDouble() : null,
      createdAt: json['createdAt'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      if (phone != null) 'phone': phone,
      if (address != null) 'address': address,
      if (balance != null) 'balance': balance,
    };
  }
}
