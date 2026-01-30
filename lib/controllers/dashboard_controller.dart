import 'package:inventory_management/view/pages/item/item_add.dart';
import 'package:inventory_management/view/pages/item/item_list_view.dart';
import 'package:inventory_management/view/pages/purchase/purchase_order_add.dart';
import 'package:inventory_management/view/pages/purchase/purchase_order_list.dart';
import 'package:inventory_management/view/pages/receipt/receipt_generate.dart';
import 'package:inventory_management/view/pages/receipt/receipt_list_view.dart';
import 'package:inventory_management/view/pages/suppliers/suppliers_add.dart';
import 'package:inventory_management/view/pages/suppliers/suppliers_list_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DashboardController extends GetxController {
  final List<Map<String, dynamic>> addPages = [
    {
      'label': 'Add Supplier',
      'icon': Icons.person_add,
      'page': const SupplierAdd(),
    },
    {'label': 'Add Item', 'icon': Icons.add_box, 'page': const ItemAdd()},
    {
      'label': 'Create Purchase Order',
      'icon': Icons.add_card,
      'page': const PurchaseOrderAdd(),
    },
    {
      'label': 'Suppliers',
      'icon': Icons.people,
      'page': const SupplierListView(),
    },
    {'label': 'Items', 'icon': Icons.inventory, 'page': const ItemListView()},
    {
      'label': 'Purchase Orders',
      'icon': Icons.list_alt,
      'page': const PurchaseOrderList(),
    },
    {
      'label': 'Generate Receipt',
      'icon': Icons.receipt_long,
      'page': const ReceiptGenerate(),
    },
    {
      'label': 'View Receipts',
      'icon': Icons.receipt,
      'page': const ReceiptListView(),
    },
  ];
}
