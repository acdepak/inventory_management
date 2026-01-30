import 'package:inventory_management/data/item_repository.dart';
import 'package:inventory_management/models/item_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ItemController extends GetxController {
  final ItemRepository _repository = ItemRepository();
  final RxList<ItemModel> itemList = <ItemModel>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadItems();
  }

  Future<void> loadItems() async {
    isLoading.value = true;
    try {
      final items = await _repository.getAllItems();
      itemList.assignAll(items);
    } catch (e, st) {
      debugPrint('Failed to load items: $e');
      debugPrintStack(stackTrace: st);
      Get.snackbar(
        'Error',
        'Failed to load items: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.1),
        colorText: Colors.red[800],
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addItem(ItemModel item) async {
    try {
      final id = await _repository.insertItem(item);
      final newItem = ItemModel(
        id: id,
        name: item.name,
        description: item.description,
        price: item.price,
        stock: item.stock,
        createdAt: item.createdAt,
      );

      itemList.add(newItem);
      update();

      Get.snackbar(
        'Success',
        'Item added successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withValues(alpha: 0.1),
        colorText: Colors.green[800],
      );
    } catch (e, st) {
      debugPrint('Failed to add item: $e');
      debugPrintStack(stackTrace: st);
      Get.snackbar(
        'Error',
        'Failed to add item: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.1),
        colorText: Colors.red[800],
      );
    }
  }

  Future<void> updateItem(ItemModel item) async {
    try {
      await _repository.updateItem(item);
      final index = itemList.indexWhere((i) => i.id == item.id);
      if (index != -1) {
        itemList[index] = item;
        update();
      }

      Get.snackbar(
        'Success',
        'Item updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withValues(alpha: 0.1),
        colorText: Colors.green[800],
      );
    } catch (e, st) {
      debugPrint('Failed to update item: $e');
      debugPrintStack(stackTrace: st);
      Get.snackbar(
        'Error',
        'Failed to update item: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.1),
        colorText: Colors.red[800],
      );
    }
  }

  Future<void> deleteItem(int id) async {
    try {
      await _repository.deleteItem(id);
      itemList.removeWhere((i) => i.id == id);
      update();

      Get.snackbar(
        'Success',
        'Item deleted successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withValues(alpha: 0.1),
        colorText: Colors.green[800],
      );
    } catch (e, st) {
      debugPrint('Failed to delete item: $e');
      debugPrintStack(stackTrace: st);
      Get.snackbar(
        'Error',
        'Failed to delete item: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.1),
        colorText: Colors.red[800],
      );
    }
  }

  Future<void> updateStock(int itemId, int quantity) async {
    try {
      await _repository.updateStock(itemId, quantity);

      // Update local list
      final index = itemList.indexWhere((i) => i.id == itemId);
      if (index != -1) {
        final item = itemList[index];
        itemList[index] = ItemModel(
          id: item.id,
          name: item.name,
          description: item.description,
          price: item.price,
          stock: item.stock + quantity,
          createdAt: item.createdAt,
        );
        update();
      }
    } catch (e, st) {
      debugPrint('Failed to update stock: $e');
      debugPrintStack(stackTrace: st);
      Get.snackbar(
        'Error',
        'Failed to update stock: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.1),
        colorText: Colors.red[800],
      );
    }
  }
}
