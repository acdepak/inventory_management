import 'package:intl/intl.dart';

class ReceiptModel {
  int? id;
  final int supplierId;
  final String supplierName;
  final DateTime receiptDate;
  final double totalAmount;
  final List<int> purchaseOrderIds;

  ReceiptModel({
    this.id,
    required this.supplierId,
    required this.supplierName,
    required this.receiptDate,
    required this.totalAmount,
    required this.purchaseOrderIds,
  });

  factory ReceiptModel.fromMap(Map<String, dynamic> map, String supplierName) {
    final idsString = map['purchase_order_ids'] as String? ?? '';
    final purchaseOrderIds = idsString
        .split(',')
        .where((id) => id.isNotEmpty)
        .map((id) => int.parse(id))
        .toList();
    return ReceiptModel(
      id: map['id'],
      supplierId: map['supplier_id'],
      supplierName: supplierName,
      receiptDate: DateTime.parse(map['receipt_date']),
      totalAmount: map['total_amount']?.toDouble() ?? 0.0,
      purchaseOrderIds: purchaseOrderIds,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'supplier_id': supplierId,
      'receipt_date': receiptDate.toIso8601String(),
      'total_amount': totalAmount,
      'purchase_order_ids': purchaseOrderIds.join(','),
    };
  }

  String get formattedReceiptDate {
    return DateFormat('yyyy-MM-dd HH:mm').format(receiptDate);
  }
}
