import 'package:inventory_management/controllers/supplier_controller.dart';
import 'package:inventory_management/models/supplier_model.dart';
import 'package:inventory_management/view/global_widgets/layout.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SupplierAdd extends StatelessWidget {
  final SupplierModel? supplierToEdit;

  const SupplierAdd({super.key, this.supplierToEdit});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SupplierController());
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(
      text: supplierToEdit?.name ?? '',
    );
    final emailController = TextEditingController(
      text: supplierToEdit?.email ?? '',
    );
    final phoneController = TextEditingController(
      text: supplierToEdit?.phone ?? '',
    );
    final addressController = TextEditingController(
      text: supplierToEdit?.address ?? '',
    );
    return Layout(
      title: supplierToEdit == null ? 'Add Supplier' : 'Edit Supplier',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildField(
                nameController,
                'Supplier Name',
                Icons.person,
                required: true,
              ),
              const SizedBox(height: 16),
              _buildField(
                emailController,
                'Email',
                Icons.email,
                required: false,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              _buildField(
                phoneController,
                'Phone',
                Icons.phone,
                required: false,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              _buildField(
                addressController,
                'Address',
                Icons.location_on,
                required: false,
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      final supplier = SupplierModel(
                        id: supplierToEdit?.id,
                        name: nameController.text,
                        email: emailController.text.isNotEmpty
                            ? emailController.text
                            : null,
                        phone: phoneController.text.isNotEmpty
                            ? phoneController.text
                            : null,
                        address: addressController.text.isNotEmpty
                            ? addressController.text
                            : null,
                      );

                      if (supplierToEdit == null) {
                        controller.addSupplier(supplier);
                      } else {
                        supplier.id = supplierToEdit!.id;
                        controller.updateSupplier(supplier);
                      }
                    }
                  },
                  child: Text(
                    supplierToEdit == null
                        ? 'Save Supplier'
                        : 'Update Supplier',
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
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        if (required && (value == null || value.isEmpty)) {
          return 'Please enter $label';
        }
        return null;
      },
    );
  }
}
