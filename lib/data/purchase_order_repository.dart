import 'package:inventory_management/data/database_helper.dart';
import 'package:inventory_management/data/item_repository.dart';
import 'package:inventory_management/data/supplier_repository.dart';
import 'package:inventory_management/models/purchase_order_item_model.dart';
import 'package:inventory_management/models/purchase_order_model.dart';

class PurchaseOrderRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final SupplierRepository _supplierRepository = SupplierRepository();
  final ItemRepository _itemRepository = ItemRepository();

  Future<int> insertPurchaseOrder(
    PurchaseOrderModel order,
    List<PurchaseOrderItemModel> items,
  ) async {
    final db = await _databaseHelper.database;

    // Start a transaction
    return await db.transaction((txn) async {
      // Insert purchase order
      final orderId = await txn.insert('purchase_orders', order.toMap());

      // Insert purchase order items
      for (var item in items) {
        final itemMap = item.toMap();
        itemMap['purchase_order_id'] = orderId;
        await txn.insert('purchase_order_items', itemMap);
      }

      return orderId;
    });
  }

  Future<List<PurchaseOrderModel>> getAllPurchaseOrders() async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'purchase_orders',
      orderBy: 'order_date DESC',
    );

    final orders = <PurchaseOrderModel>[];

    for (var map in maps) {
      final supplierName = await _supplierRepository.getSupplierName(
        map['supplier_id'],
      );
      orders.add(PurchaseOrderModel.fromMap(map, supplierName));
    }

    return orders;
  }

  Future<List<PurchaseOrderModel>> getPendingPurchaseOrdersBySupplier(
    int supplierId,
  ) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'purchase_orders',
      where: 'supplier_id = ? AND status = ?',
      whereArgs: [supplierId, 'pending'],
      orderBy: 'order_date ASC',
    );

    final orders = <PurchaseOrderModel>[];
    final supplierName = await _supplierRepository.getSupplierName(supplierId);

    for (var map in maps) {
      orders.add(PurchaseOrderModel.fromMap(map, supplierName));
    }

    return orders;
  }

  Future<List<PurchaseOrderItemModel>> getPurchaseOrderItems(
    int purchaseOrderId,
  ) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'purchase_order_items',
      where: 'purchase_order_id = ?',
      whereArgs: [purchaseOrderId],
    );

    final items = <PurchaseOrderItemModel>[];

    for (var map in maps) {
      final itemName = await _itemRepository.getItemName(map['item_id']);
      items.add(PurchaseOrderItemModel.fromMap(map, itemName));
    }

    return items;
  }

  Future<int> updatePurchaseOrderStatus(int orderId, String status) async {
    final db = await _databaseHelper.database;

    // Get the order to update stock
    final order = await getPurchaseOrderById(orderId);
    if (order == null) return 0;

    if (status == 'processed') {
      // Update stock for all items in the order
      final items = await getPurchaseOrderItems(orderId);
      for (var item in items) {
        await _itemRepository.updateStock(item.itemId, item.quantity.toInt());
      }
    }

    return await db.update(
      'purchase_orders',
      {'status': status},
      where: 'id = ?',
      whereArgs: [orderId],
    );
  }

  Future<PurchaseOrderModel?> getPurchaseOrderById(int id) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'purchase_orders',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      final supplierName = await _supplierRepository.getSupplierName(
        maps.first['supplier_id'],
      );
      return PurchaseOrderModel.fromMap(maps.first, supplierName);
    }
    return null;
  }

  Future<double> getTotalAmountForOrders(List<int> orderIds) async {
    if (orderIds.isEmpty) return 0.0;

    final db = await _databaseHelper.database;
    final placeholders = List.filled(orderIds.length, '?').join(',');

    final result = await db.rawQuery(
      'SELECT SUM(total_amount) as total FROM purchase_orders WHERE id IN ($placeholders)',
      orderIds,
    );

    if (result.isEmpty || result.first['total'] == null) {
      return 0.0;
    }

    return (result.first['total'] as num).toDouble();
  }
}
