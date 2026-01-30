class PurchaseOrderItemModel {
  int? id;
  final int purchaseOrderId;
  final int itemId;
  final String itemName;
  final double quantity;
  final double price;
  final double total;

  PurchaseOrderItemModel({
    this.id,
    required this.purchaseOrderId,
    required this.itemId,
    required this.itemName,
    required this.quantity,
    required this.price,
    required this.total,
  });

  factory PurchaseOrderItemModel.fromMap(
    Map<String, dynamic> map,
    String itemName,
  ) {
    return PurchaseOrderItemModel(
      id: map['id'],
      purchaseOrderId: map['purchase_order_id'],
      itemId: map['item_id'],
      itemName: itemName,
      quantity: map['quantity']?.toDouble() ?? 0.0,
      price: map['price']?.toDouble() ?? 0.0,
      total: map['total']?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'purchase_order_id': purchaseOrderId,
      'item_id': itemId,
      'quantity': quantity,
      'price': price,
      'total': total,
    };
  }
}
