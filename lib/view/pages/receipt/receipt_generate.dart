import 'package:inventory_management/controllers/purchase_order_controller.dart';
import 'package:inventory_management/controllers/receipt_controller.dart';
import 'package:inventory_management/controllers/supplier_controller.dart';
import 'package:inventory_management/models/purchase_order_model.dart';
import 'package:inventory_management/utils/currency_utils.dart';
import 'package:inventory_management/view/global_widgets/layout.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ReceiptGenerate extends StatefulWidget {
  const ReceiptGenerate({super.key});

  @override
  State<ReceiptGenerate> createState() => _ReceiptGenerateState();
}

class _ReceiptGenerateState extends State<ReceiptGenerate> {
  final PurchaseOrderController orderController = Get.put(
    PurchaseOrderController(),
  );
  final ReceiptController receiptController = Get.put(ReceiptController());
  final SupplierController supplierController = Get.put(SupplierController());

  final Map<int, bool> selectedOrders = {};
  int? selectedSupplierId;
  List<PurchaseOrderModel> pendingOrders = [];

  @override
  void initState() {
    super.initState();
    supplierController.loadSuppliers();
    orderController.loadPurchaseOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (supplierController.isLoading.value ||
          orderController.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      return Layout(
        title: 'Generate Receipt',
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Supplier Selection
              _buildSectionHeader('Select Supplier'),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    isExpanded: true,
                    value: selectedSupplierId,
                    hint: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text('Select Supplier'),
                    ),
                    items: supplierController.supplierList.map((supplier) {
                      return DropdownMenuItem<int>(
                        value: supplier.id,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(supplier.name),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) async {
                      setState(() {
                        selectedSupplierId = value;
                        selectedOrders.clear();
                      });

                      if (value != null) {
                        pendingOrders = await orderController
                            .getPendingOrdersBySupplier(value);
                        setState(() {});
                      }
                    },
                  ),
                ),
              ),

              if (selectedSupplierId != null) ...[
                const SizedBox(height: 24),

                // Pending Orders
                _buildSectionHeader('Select Pending Orders'),
                if (pendingOrders.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text('No pending orders for this supplier'),
                    ),
                  )
                else
                  ...pendingOrders.map((order) {
                    return _buildOrderCard(order);
                  }),

                // Summary
                if (selectedOrders.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  _buildSectionHeader('Receipt Summary'),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          for (var order in pendingOrders)
                            if (order.id != null &&
                                selectedOrders[order.id] == true)
                              ListTile(
                                title: Text('Order #${order.id}'),
                                subtitle: Text(order.formattedOrderDate),
                                trailing: Text(order.totalAmount.formatNpr()),
                              ),
                          const Divider(),
                          ListTile(
                            title: const Text(
                              'Total Amount',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            trailing: Text(
                              _calculateTotal().formatNpr(),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.green,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Generate Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () => _generateReceipt(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                      ),
                      child: const Text(
                        'Generate Receipt',
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      );
    });
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildOrderCard(PurchaseOrderModel order) {
    final id = order.id;
    return Card(
      margin: const EdgeInsets.only(bottom: 8.0),
      child: CheckboxListTile(
        title: Text('Order #${order.id}'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Date: ${order.formattedOrderDate}'),
            Text(
              'Items: ${order.totalItems} | Amount: ${order.totalAmount.formatNpr()}',
            ),
          ],
        ),
        value: id != null ? (selectedOrders[id] ?? false) : false,
        onChanged: id == null
            ? null
            : (value) {
                setState(() {
                  selectedOrders[id] = value ?? false;
                });
              },
      ),
    );
  }

  double _calculateTotal() {
    return pendingOrders.fold(0.0, (sum, order) {
      final id = order.id;
      if (id != null && selectedOrders[id] == true) {
        return sum + order.totalAmount;
      }
      return sum;
    });
  }

  Future<void> _generateReceipt() async {
    final selectedOrderIds = selectedOrders.entries
        .where((entry) => entry.value)
        .map((entry) => entry.key)
        .toList();
    if (selectedOrderIds.isEmpty) {
      Get.snackbar(
        'Error',
        'Please select at least one order',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.1),
        colorText: Colors.red[800],
      );
      return;
    }

    if (selectedSupplierId == null) {
      Get.snackbar(
        'Error',
        'Please select a supplier',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.1),
        colorText: Colors.red[800],
      );
      return;
    }

    final sid = selectedSupplierId!;

    final supplier = supplierController.supplierList.firstWhere(
      (s) => s.id == sid,
    );

    final totalAmount = _calculateTotal();

    // Generate receipt
    await receiptController.generateReceipt(
      supplierId: sid,
      supplierName: supplier.name,
      purchaseOrderIds: selectedOrderIds,
      totalAmount: totalAmount,
    );

    // Mark orders as processed
    for (var orderId in selectedOrderIds.whereType<int>()) {
      orderController.markAsProcessed(orderId);
    }

    // Refresh pending orders
    pendingOrders = await orderController.getPendingOrdersBySupplier(sid);

    // Clear selection
    setState(() {
      selectedOrders.clear();
    });
  }
}
