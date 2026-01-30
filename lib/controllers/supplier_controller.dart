import 'package:inventory_management/data/supplier_repository.dart';
import 'package:inventory_management/models/supplier_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SupplierController extends GetxController {
  final SupplierRepository _repository = SupplierRepository();
  final RxList<SupplierModel> supplierList = <SupplierModel>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadSuppliers();
  }

  Future<void> loadSuppliers() async {
    isLoading.value = true;
    try {
      final suppliers = await _repository.getAllSuppliers();
      supplierList.assignAll(suppliers);
    } catch (e, st) {
      debugPrint('Failed to load suppliers: $e');
      debugPrintStack(stackTrace: st);
      Get.snackbar(
        'Error',
        'Failed to load suppliers: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.1),
        colorText: Colors.red[800],
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addSupplier(SupplierModel supplier) async {
    try {
      final id = await _repository.insertSupplier(supplier);
      supplier.id = id;
      supplierList.add(supplier);
      update();

      Get.snackbar(
        'Success',
        'Supplier added successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withValues(alpha: 0.1),
        colorText: Colors.green[800],
      );
    } catch (e, st) {
      debugPrint('Failed to add supplier: $e');
      debugPrintStack(stackTrace: st);
      Get.snackbar(
        'Error',
        'Failed to add supplier: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.1),
        colorText: Colors.red[800],
      );
    }
  }

  Future<void> updateSupplier(SupplierModel supplier) async {
    try {
      await _repository.updateSupplier(supplier);
      final index = supplierList.indexWhere((s) => s.id == supplier.id);
      if (index != -1) {
        supplierList[index] = supplier;
        update();
      }

      Get.snackbar(
        'Success',
        'Supplier updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withValues(alpha: 0.1),
        colorText: Colors.green[800],
      );
    } catch (e, st) {
      debugPrint('Failed to update supplier: $e');
      debugPrintStack(stackTrace: st);
      Get.snackbar(
        'Error',
        'Failed to update supplier: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.1),
        colorText: Colors.red[800],
      );
    }
  }

  Future<void> deleteSupplier(int id) async {
    try {
      await _repository.deleteSupplier(id);
      supplierList.removeWhere((s) => s.id == id);
      update();

      Get.snackbar(
        'Success',
        'Supplier deleted successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withValues(alpha: 0.1),
        colorText: Colors.green[800],
      );
    } catch (e, st) {
      debugPrint('Failed to delete supplier: $e');
      debugPrintStack(stackTrace: st);
      Get.snackbar(
        'Error',
        'Failed to delete supplier: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.1),
        colorText: Colors.red[800],
      );
    }
  }
}
