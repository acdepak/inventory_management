import 'package:inventory_management/data/purchase_order_repository.dart';
import 'package:inventory_management/models/purchase_order_item_model.dart';
import 'package:inventory_management/models/purchase_order_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PurchaseOrderController extends GetxController {
  final PurchaseOrderRepository repository = PurchaseOrderRepository();
  final RxList<PurchaseOrderModel> purchaseOrderList =
      <PurchaseOrderModel>[].obs;
  final RxList<PurchaseOrderItemModel> purchaseOrderItems =
      <PurchaseOrderItemModel>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadPurchaseOrders();
  }

  Future<void> loadPurchaseOrders() async {
    isLoading.value = true;
    try {
      final orders = await repository.getAllPurchaseOrders();
      purchaseOrderList.assignAll(orders);

      // Load all items
      final allItems = <PurchaseOrderItemModel>[];
      for (var order in orders) {
        final id = order.id;
        if (id == null) continue;
        final items = await repository.getPurchaseOrderItems(id);
        allItems.addAll(items);
      }
      purchaseOrderItems.assignAll(allItems);
    } catch (e, st) {
      debugPrint('Failed to load purchase orders: $e');
      debugPrintStack(stackTrace: st);
      Get.snackbar(
        'Error',
        'Failed to load purchase orders: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.1),
        colorText: Colors.red[800],
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addPurchaseOrder(
    PurchaseOrderModel order,
    List<PurchaseOrderItemModel> items,
  ) async {
    try {
      final id = await repository.insertPurchaseOrder(order, items);

      final newOrder = PurchaseOrderModel(
        id: id,
        orderDate: order.orderDate,
        status: order.status,
        supplierId: order.supplierId,
        supplierName: order.supplierName,
        totalAmount: order.totalAmount,
        totalItems: order.totalItems,
      );

      final updatedItems = items.asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;

        return PurchaseOrderItemModel(
          id: purchaseOrderItems.length + index + 1,
          purchaseOrderId: id,
          itemId: item.itemId,
          itemName: item.itemName,
          quantity: item.quantity,
          price: item.price,
          total: item.price,
        );
      }).toList();

      purchaseOrderList.add(newOrder);
      purchaseOrderItems.addAll(updatedItems);
      update();

      Get.snackbar(
        'Success',
        'Purchase order created successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withValues(alpha: 0.1),
        colorText: Colors.green[800],
      );
    } catch (e, st) {
      debugPrint('Failed to create purchase order: $e');
      debugPrintStack(stackTrace: st);
      Get.snackbar(
        'Error',
        'Failed to create purchase order: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.1),
        colorText: Colors.red[800],
      );
    }
  }

  Future<void> markAsProcessed(int orderId) async {
    try {
      await repository.updatePurchaseOrderStatus(orderId, 'processed');

      final index = purchaseOrderList.indexWhere(
        (order) => order.id == orderId,
      );
      if (index != -1) {
        purchaseOrderList[index] = PurchaseOrderModel(
          id: purchaseOrderList[index].id,
          supplierId: purchaseOrderList[index].supplierId,
          supplierName: purchaseOrderList[index].supplierName,
          orderDate: purchaseOrderList[index].orderDate,
          status: 'processed',
          totalAmount: purchaseOrderList[index].totalAmount,
          totalItems: purchaseOrderList[index].totalItems,
        );
        update();
      }

      Get.snackbar(
        'Success',
        'Purchase order marked as processed',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withValues(alpha: 0.1),
        colorText: Colors.green[800],
      );
    } catch (e, st) {
      debugPrint('Failed to update order status: $e');
      debugPrintStack(stackTrace: st);
      Get.snackbar(
        'Error',
        'Failed to update order status: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.1),
        colorText: Colors.red[800],
      );
    }
  }

  Future<List<PurchaseOrderModel>> getPendingOrdersBySupplier(
    int supplierId,
  ) async {
    try {
      return await repository.getPendingPurchaseOrdersBySupplier(supplierId);
    } catch (e, st) {
      debugPrint('Failed to load pending orders: $e');
      debugPrintStack(stackTrace: st);
      Get.snackbar(
        'Error',
        'Failed to load pending orders: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.1),
        colorText: Colors.red[800],
      );
      return [];
    }
  }

  Future<double> getTotalAmountForOrders(List<int> orderIds) async {
    try {
      return await repository.getTotalAmountForOrders(orderIds);
    } catch (e, st) {
      debugPrint('Failed to get total amount for orders: $e');
      debugPrintStack(stackTrace: st);
      return 0.0;
    }
  }
}
