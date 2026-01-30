import 'package:inventory_management/controllers/purchase_order_controller.dart';
import 'package:inventory_management/utils/currency_utils.dart';
import 'package:inventory_management/view/global_widgets/layout.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PurchaseOrderList extends StatelessWidget {
  const PurchaseOrderList({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(PurchaseOrderController());
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      return Layout(
        title: 'Purchase Orders',
        body: RefreshIndicator(
          onRefresh: () => controller.loadPurchaseOrders(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: controller.purchaseOrderList.length,
            itemBuilder: (context, index) {
              final order = controller.purchaseOrderList[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 12.0),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Order #${order.id}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Chip(
                            label: Text(
                              order.status.toUpperCase(),
                              style: TextStyle(
                                color: order.status == 'pending'
                                    ? Colors.orange[800]
                                    : Colors.green[800],
                                fontSize: 12,
                              ),
                            ),
                            backgroundColor: order.status == 'pending'
                                ? Colors.orange[50]
                                : Colors.green[50],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Supplier: ${order.supplierName}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Date: ${order.formattedOrderDate}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Total Items: ${order.totalItems}',
                                style: const TextStyle(fontSize: 14),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Amount: ${order.totalAmount.formatNpr()}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                          if (order.status == 'pending')
                            ElevatedButton(
                              onPressed: () {
                                final id = order.id;
                                if (id == null) {
                                  Get.snackbar(
                                    'Error',
                                    'Order ID is not available',
                                    snackPosition: SnackPosition.BOTTOM,
                                    backgroundColor: Colors.red.withValues(
                                      alpha: 0.1,
                                    ),
                                    colorText: Colors.red[800],
                                  );
                                  return;
                                }
                                _showOrderDetails(context, id);
                              },
                              child: const Text('View Details'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      );
    });
  }

  void _showOrderDetails(BuildContext context, int orderId) async {
    final controller = Get.find<PurchaseOrderController>();
    final items = await controller.repository.getPurchaseOrderItems(orderId);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Order Details'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return ListTile(
                title: Text(item.itemName),
                subtitle: Text(
                  'Qty: ${item.quantity} × ${item.price.formatNpr()}',
                ),
                trailing: Text(item.total.formatNpr()),
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Close')),
        ],
      ),
    );
  }
}
