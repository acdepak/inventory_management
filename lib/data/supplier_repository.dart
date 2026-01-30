import 'package:inventory_management/models/supplier_model.dart';
import 'package:inventory_management/data/database_helper.dart';

class SupplierRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  Future<int> insertSupplier(SupplierModel supplier) async {
    final db = await _databaseHelper.database;
    final id = await db.insert('suppliers', supplier.toMap());
    return id;
  }

  Future<List<SupplierModel>> getAllSuppliers() async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'suppliers',
      orderBy: 'name ASC',
    );
    return List.generate(maps.length, (i) {
      return SupplierModel.fromMap(maps[i]);
    });
  }

  Future<SupplierModel?> getSupplierById(int id) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'suppliers',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return SupplierModel.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateSupplier(SupplierModel supplier) async {
    final db = await _databaseHelper.database;
    return await db.update(
      'suppliers',
      supplier.toMap(),
      where: 'id = ?',
      whereArgs: [supplier.id],
    );
  }

  Future<int> deleteSupplier(int id) async {
    final db = await _databaseHelper.database;
    return await db.delete('suppliers', where: 'id = ?', whereArgs: [id]);
  }

  Future<String> getSupplierName(int id) async {
    final supplier = await getSupplierById(id);
    return supplier?.name ?? 'Unknown Supplier';
  }
}
