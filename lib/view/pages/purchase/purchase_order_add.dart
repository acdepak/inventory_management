import 'package:inventory_management/controllers/item_controller.dart';
import 'package:inventory_management/controllers/purchase_order_controller.dart';
import 'package:inventory_management/controllers/supplier_controller.dart';
import 'package:inventory_management/models/item_model.dart';
import 'package:inventory_management/models/purchase_order_item_model.dart';
import 'package:inventory_management/models/purchase_order_model.dart';
import 'package:inventory_management/utils/currency_utils.dart';
import 'package:inventory_management/view/global_widgets/layout.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PurchaseOrderAdd extends StatefulWidget {
  const PurchaseOrderAdd({super.key});

  @override
  State<PurchaseOrderAdd> createState() => _PurchaseOrderAddState();
}

class _PurchaseOrderAddState extends State<PurchaseOrderAdd> {
  final SupplierController supplierController = Get.put(SupplierController());
  final ItemController itemController = Get.put(ItemController());
  final PurchaseOrderController orderController = Get.put(
    PurchaseOrderController(),
  );

  int? selectedSupplierId;
  final List<Map<String, dynamic>> selectedItems = [];
  final Map<int, TextEditingController> quantityControllers = {};

  @override
  void initState() {
    super.initState();
    supplierController.loadSuppliers();
    itemController.loadItems();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (supplierController.isLoading.value ||
          itemController.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      return Layout(
        title: 'Create Purchase Order',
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
                    onChanged: (value) {
                      setState(() {
                        selectedSupplierId = value;
                      });
                    },
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Items Selection
              _buildSectionHeader('Add Items'),
              ...itemController.itemList.map((item) {
                return _buildItemCard(item);
              }),

              const SizedBox(height: 24),

              // Summary
              if (selectedItems.isNotEmpty) ...[
                _buildSectionHeader('Order Summary'),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        for (var item in selectedItems)
                          ListTile(
                            title: Text(item['name']),
                            trailing: Text(
                              '${item['quantity']} × ${(item['price'] as num).formatNpr()} = ${((item['quantity'] as num) * (item['price'] as num)).formatNpr()}',
                            ),
                          ),
                        const Divider(),
                        ListTile(
                          title: const Text(
                            'Total',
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
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _canSubmit() ? () => _submitOrder() : null,
                  child: const Text(
                    'Create Purchase Order',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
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

  Widget _buildItemCard(ItemModel item) {
    // final hasQuantity = quantityControllers.containsKey(item.id);
    // final quantity = hasQuantity ? quantityControllers[item.id]!.text : '';
    return Card(
      margin: const EdgeInsets.only(bottom: 8.0),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  if (item.description != null)
                    Text(
                      item.description!,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  Text(
                    'Price: ${item.price.formatNpr()} | Stock: ${item.stock}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 80,
              child: TextField(
                controller: quantityControllers[item.id ?? 0] ??=
                    TextEditingController(),
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Qty',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 8),
                ),
                onChanged: (value) {
                  final qty = int.tryParse(value) ?? 0;
                  final index = selectedItems.indexWhere(
                    (i) => i['id'] == item.id,
                  );

                  if (qty > 0) {
                    if (index == -1) {
                      selectedItems.add({
                        'id': item.id,
                        'name': item.name,
                        'price': item.price,
                        'quantity': qty,
                      });
                    } else {
                      selectedItems[index]['quantity'] = qty;
                    }
                  } else if (index != -1) {
                    selectedItems.removeAt(index);
                  }

                  setState(() {});
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _calculateTotal() {
    return selectedItems.fold<double>(0.0, (sum, item) {
      return sum + (item['price'] * item['quantity']);
    });
  }

  bool _canSubmit() {
    return selectedSupplierId != null && selectedItems.isNotEmpty;
  }

  void _submitOrder() {
    if (!_canSubmit()) {
      Get.snackbar(
        'Error',
        'Please select a supplier and add items',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.1),
        colorText: Colors.red[800],
      );
      return;
    }

    final supplier = supplierController.supplierList.firstWhere(
      (s) => s.id == selectedSupplierId,
    );
    final totalAmount = _calculateTotal();
    final totalItems = selectedItems.fold(
      0.0,
      (sum, item) => sum + item['quantity'],
    );

    // Create purchase order
    final order = PurchaseOrderModel(
      supplierId: selectedSupplierId!,
      supplierName: supplier.name,
      orderDate: DateTime.now(),
      status: 'pending',
      totalAmount: totalAmount,
      totalItems: totalItems.toInt(),
    );

    // Create purchase order items
    final orderItems = selectedItems.map((item) {
      return PurchaseOrderItemModel(
        purchaseOrderId: 0, // Will be set after order creation
        itemId: item['id'],
        itemName: item['name'],
        quantity: item['quantity'].toDouble(),
        price: item['price'],
        total: item['price'] * item['quantity'],
      );
    }).toList();

    orderController.addPurchaseOrder(order, orderItems);

    // Clear form
    setState(() {
      selectedSupplierId = null;
      selectedItems.clear();
      for (var controller in quantityControllers.values) {
        controller.clear();
      }
    });
  }

  @override
  void dispose() {
    for (var controller in quantityControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }
}
