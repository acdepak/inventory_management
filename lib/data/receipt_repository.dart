import 'package:inventory_management/data/database_helper.dart';
import 'package:inventory_management/data/supplier_repository.dart';
import 'package:inventory_management/models/receipt_model.dart';

class ReceiptRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final SupplierRepository _supplierRepository = SupplierRepository();

  Future<int> insertReceipt(ReceiptModel receipt) async {
    final db = await _databaseHelper.database;
    final id = await db.insert('receipts', receipt.toMap());
    return id;
  }

  Future<List<ReceiptModel>> getAllReceipts() async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'receipts',
      orderBy: 'receipt_date DESC',
    );
    final receipts = <ReceiptModel>[];

    for (var map in maps) {
      final supplierName = await _supplierRepository.getSupplierName(
        map['supplier_id'],
      );
      receipts.add(ReceiptModel.fromMap(map, supplierName));
    }

    return receipts;
  }

  Future<ReceiptModel?> getReceiptById(int id) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'receipts',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      final supplierName = await _supplierRepository.getSupplierName(
        maps.first['supplier_id'],
      );
      return ReceiptModel.fromMap(maps.first, supplierName);
    }
    return null;
  }
}
