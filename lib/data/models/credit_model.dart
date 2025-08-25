import 'package:flutter/material.dart';

class Credit {
  final String id; // Added id field
  final String transactionType;
  final String customerId;
  final String customerName;
  final double totalAmount;
  final double receivable;
  final String description;
  final String category;
  final String type;
  final DateTime date;
  final DateTime? dueDate;
  final bool isRecurring;
  final String? image;
  final String user;

  Credit({
    required this.id, // Added id
    required this.transactionType,
    required this.customerId,
    required this.customerName,
    required this.totalAmount,
    required this.receivable,
    required this.description,
    required this.category,
    required this.type,
    required this.date,
    this.dueDate,
    required this.isRecurring,
    this.image,
    required this.user,
  });

  factory Credit.fromJson(Map<String, dynamic> json) {
    debugPrint('Parsing JSON for credit: $json');
    final customerName = json['customerId'] is Map<String, dynamic>
        ? json['customerId']['name']?.toString() ?? 'Unknown Customer'
        : 'Unknown Customer';
    debugPrint('Extracted customerName: $customerName');

    return Credit(
      id: json['_id']?.toString() ?? '',
      transactionType: json['transactionType']?.toString() ?? 'receivable',
      customerId: json['customerId'] is Map<String, dynamic>
          ? json['customerId']['_id']?.toString() ?? ''
          : json['customerId']?.toString() ?? '',
      customerName: customerName,
      totalAmount:
          (json['totalAmount'] is num) ? json['totalAmount'].toDouble() : 0.0,
      receivable:
          (json['receivable'] is num) ? json['receivable'].toDouble() : 0.0,
      description: json['description']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
      dueDate: json['dueDate'] != null
          ? DateTime.tryParse(json['dueDate'].toString())
          : null,
      isRecurring: json['isRecurring'] is bool ? json['isRecurring'] : false,
      image: json['transactionImage']?.toString(),
      user: json['userId']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'transactionType': transactionType,
      'customerId': customerId,
      'customerName': customerName,
      'totalAmount': totalAmount,
      'receivable': receivable,
      'description': description,
      'category': category,
      'type': type,
      'date': date.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'isRecurring': isRecurring,
      'transactionImage': image,
      'user': user,
    };
  }
}
