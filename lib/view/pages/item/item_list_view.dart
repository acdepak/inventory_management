import 'package:inventory_management/controllers/item_controller.dart';
import 'package:inventory_management/utils/currency_utils.dart';
import 'package:inventory_management/view/global_widgets/layout.dart';
import 'package:inventory_management/view/global_widgets/table_layout.dart';
import 'package:inventory_management/view/pages/item/item_add.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ItemListView extends StatelessWidget {
  const ItemListView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ItemController());
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      return Layout(
        title: 'Item List',
        body: TableLayout(
          columns: const [
            DataColumn(label: Text('S.N')),
            DataColumn(label: Text('Name')),
            DataColumn(label: Text('Description')),
            DataColumn(label: Text('Price')),
            DataColumn(label: Text('Stock')),
            DataColumn(label: Text('Action')),
          ],
          rows: controller.itemList.asMap().entries.map((entry) {
            int index = entry.key;
            var item = entry.value;

            return DataRow(
              cells: [
                DataCell(Text((index + 1).toString())),
                DataCell(Text(item.name)),
                DataCell(Text(item.description ?? '')),
                DataCell(Text(item.price.formatNpr())),
                DataCell(
                  Chip(
                    label: Text('${item.stock}'),
                    backgroundColor: item.stock > 0
                        ? Colors.green[50]
                        : Colors.red[50],
                  ),
                ),
                DataCell(
                  PopupMenuButton(
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        child: const Text('Edit'),
                        onTap: () {
                          Future.delayed(Duration.zero, () {
                            Get.to(() => ItemAdd(itemToEdit: item));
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
                            final id = item.id;
                            if (id == null) {
                              Get.snackbar(
                                'Error',
                                'Item ID not available',
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: Colors.red.withValues(
                                  alpha: 0.1,
                                ),
                                colorText: Colors.red[800],
                              );
                              return;
                            }
                            _showDeleteDialog(context, controller, id);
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
    ItemController controller,
    int id,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Item'),
        content: const Text('Are you sure you want to delete this item?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              controller.deleteItem(id);
              Get.back();
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
