import 'package:intl/intl.dart';

class PurchaseOrderModel {
  int? id;
  final int supplierId;
  final String supplierName;
  final DateTime orderDate;
  final String status; // 'pending', 'processed'
  final double totalAmount;
  final int totalItems;

  PurchaseOrderModel({
    this.id,
    required this.supplierId,
    required this.supplierName,
    required this.orderDate,
    required this.status,
    required this.totalAmount,
    required this.totalItems,
  });

  factory PurchaseOrderModel.fromMap(
    Map<String, dynamic> map,
    String supplierName,
  ) {
    return PurchaseOrderModel(
      id: map['id'],
      supplierId: map['supplier_id'],
      supplierName: supplierName,
      orderDate: DateTime.parse(map['order_date']),
      status: map['status'],
      totalAmount: map['total_amount']?.toDouble() ?? 0.0,
      totalItems: map['total_items'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'supplier_id': supplierId,
      'order_date': orderDate.toIso8601String(),
      'status': status,
      'total_amount': totalAmount,
      'total_items': totalItems,
    };
  }

  String get formattedOrderDate {
    return DateFormat('yyyy-MM-dd HH:mm').format(orderDate);
  }
}
