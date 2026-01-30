import 'package:inventory_management/data/receipt_repository.dart';
import 'package:inventory_management/models/receipt_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ReceiptController extends GetxController {
  final ReceiptRepository _repository = ReceiptRepository();
  final RxList<ReceiptModel> receiptList = <ReceiptModel>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadReceipts();
  }

  Future<void> loadReceipts() async {
    isLoading.value = true;
    try {
      final receipts = await _repository.getAllReceipts();
      receiptList.assignAll(receipts);
    } catch (e, st) {
      debugPrint('Failed to load receipts: $e');
      debugPrintStack(stackTrace: st);
      Get.snackbar(
        'Error',
        'Failed to load receipts: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.1),
        colorText: Colors.red[800],
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> generateReceipt({
    required int supplierId,
    required String supplierName,
    required List<int> purchaseOrderIds,
    required double totalAmount,
  }) async {
    try {
      final receipt = ReceiptModel(
        supplierId: supplierId,
        supplierName: supplierName,
        receiptDate: DateTime.now(),
        totalAmount: totalAmount,
        purchaseOrderIds: purchaseOrderIds,
      );
      final id = await _repository.insertReceipt(receipt);
      receipt.id = id;
      receiptList.add(receipt);
      update();

      Get.snackbar(
        'Success',
        'Receipt generated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withValues(alpha: 0.1),
        colorText: Colors.green[800],
      );
    } catch (e, st) {
      debugPrint('Failed to generate receipt: $e');
      debugPrintStack(stackTrace: st);
      Get.snackbar(
        'Error',
        'Failed to generate receipt: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.1),
        colorText: Colors.red[800],
      );
    }
  }
}
