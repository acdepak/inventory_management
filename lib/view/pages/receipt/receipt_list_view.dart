import 'package:inventory_management/controllers/receipt_controller.dart';
import 'package:inventory_management/utils/currency_utils.dart';
import 'package:inventory_management/view/global_widgets/layout.dart';
import 'package:inventory_management/view/global_widgets/table_layout.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ReceiptListView extends StatelessWidget {
  const ReceiptListView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ReceiptController());
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      return Layout(
        title: 'Receipts',
        body: TableLayout(
          columns: const [
            // DataColumn(label: Text('S.N')),
            DataColumn(label: Text('Receipt #')),
            DataColumn(label: Text('Supplier')),
            DataColumn(label: Text('Date')),
            DataColumn(label: Text('Amount')),
            DataColumn(label: Text('Orders')),
          ],
          rows: controller.receiptList.map((receipt) {
            return DataRow(
              cells: [
                // DataCell(Text((index + 1).toString())),
                DataCell(Text('#${receipt.id}')),
                DataCell(Text(receipt.supplierName)),
                DataCell(Text(receipt.formattedReceiptDate)),
                DataCell(Text(receipt.totalAmount.formatNpr())),
                DataCell(
                  Text(receipt.purchaseOrderIds.map((id) => '#$id').join(', ')),
                ),
              ],
            );
          }).toList(),
        ),
      );
    });
  }
}
