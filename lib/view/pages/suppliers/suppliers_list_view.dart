import 'package:inventory_management/controllers/supplier_controller.dart';
import 'package:inventory_management/view/global_widgets/layout.dart';
import 'package:inventory_management/view/global_widgets/table_layout.dart';
import 'package:inventory_management/view/pages/suppliers/suppliers_add.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SupplierListView extends StatelessWidget {
  const SupplierListView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SupplierController());

    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      return Layout(
        title: 'Supplier List',
        body: TableLayout(
          columns: const [
            DataColumn(label: Text('S.N')),
            DataColumn(label: Text('Name')),
            DataColumn(label: Text('Email')),
            DataColumn(label: Text('Phone')),
            DataColumn(label: Text('Address')),
            DataColumn(label: Text('Action')),
          ],
          rows: controller.supplierList.asMap().entries.map((entry) {
            int index = entry.key;
            var supplier = entry.value;

            return DataRow(
              cells: [
                DataCell(Text((index + 1).toString())),
                DataCell(Text(supplier.name)),
                DataCell(Text(supplier.email ?? '')),
                DataCell(Text(supplier.phone ?? '')),
                DataCell(Text(supplier.address ?? '')),
                DataCell(
                  PopupMenuButton(
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        child: const Text('Edit'),
                        onTap: () {
                          Future.delayed(Duration.zero, () {
                            Get.to(() => SupplierAdd(supplierToEdit: supplier));
                          });
                        },
                      ),
                      PopupMenuItem(
                        child: const Text(
                          'Delete',
                          style: TextStyle(color: Colors.red),
                        ),
                        onTap: () {
                          Future.delayed(Duration.zero, () {
                            final sid = supplier.id;
                            if (sid == null) {
                              Get.snackbar(
                                'Error',
                                'Supplier ID not available',
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: Colors.red.withValues(
                                  alpha: 0.1,
                                ),
                                colorText: Colors.red[800],
                              );
                              return;
                            }
                            _showDeleteDialog(context, controller, sid);
                          });
                        },
                      ),
                    ],
                    child: const Icon(Icons.more_vert),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      );
    });
  }

  void _showDeleteDialog(
    BuildContext context,
    SupplierController controller,
    int id,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Supplier'),
        content: const Text('Are you sure you want to delete this supplier?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              controller.deleteSupplier(id);
              Get.back();
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
