import 'package:inventory_management/controllers/item_controller.dart';
import 'package:inventory_management/models/item_model.dart';
import 'package:inventory_management/view/global_widgets/layout.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ItemAdd extends StatelessWidget {
  final ItemModel? itemToEdit;

  const ItemAdd({super.key, this.itemToEdit});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ItemController());
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: itemToEdit?.name ?? '');
    final descriptionController = TextEditingController(
      text: itemToEdit?.description ?? '',
    );
    final priceController = TextEditingController(
      text: itemToEdit?.price.toString() ?? '',
    );
    final stockController = TextEditingController(
      text: itemToEdit == null ? '0' : itemToEdit!.stock.toString(),
    );
    return Layout(
      title: itemToEdit == null ? 'Add Item' : 'Edit Item',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildField(
                nameController,
                'Item Name',
                Icons.shopping_bag,
                required: true,
              ),
              const SizedBox(height: 16),
              _buildField(
                descriptionController,
                'Description',
                Icons.description,
                required: false,
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              _buildField(
                priceController,
                'Price',
                Icons.attach_money,
                required: true,
                keyboardType: TextInputType.number,
                prefixText: 'रू ',
              ),
              const SizedBox(height: 16),
              _buildField(
                stockController,
                'Stock',
                Icons.inventory,
                required: true,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      final price =
                          double.tryParse(priceController.text) ?? 0.0;
                      final stock = int.tryParse(stockController.text) ?? 0;

                      if (itemToEdit == null) {
                        // New item -> id should be null
                        final item = ItemModel(
                          id: null,
                          name: nameController.text,
                          description: descriptionController.text.isNotEmpty
                              ? descriptionController.text
                              : null,
                          price: price,
                          stock: stock,
                        );
                        controller.addItem(item);
                      } else {
                        // Editing -> id is non-null
                        final item = ItemModel(
                          id: itemToEdit!.id,
                          name: nameController.text,
                          description: descriptionController.text.isNotEmpty
                              ? descriptionController.text
                              : null,
                          price: price,
                          stock: stock,
                        );
                        controller.updateItem(item);
                      }
                    }
                  },
                  child: Text(
                    itemToEdit == null ? 'Save Item' : 'Update Item',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool required = true,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? prefixText,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        prefixText: prefixText,
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        if (required && (value == null || value.isEmpty)) {
          return 'Please enter $label';
        }
        if (keyboardType == TextInputType.number &&
            value != null &&
            value.isNotEmpty) {
          final parsed = double.tryParse(value);
          if (parsed == null) {
            return 'Please enter a valid number';
          }
          if (parsed <= 0) {
            return 'Value must be greater than 0';
          }
        }
        return null;
      },
    );
  }
}
