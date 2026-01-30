import 'package:inventory_management/data/database_helper.dart';
import 'package:inventory_management/models/item_model.dart';

class ItemRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  Future<int> insertItem(ItemModel item) async {
    final db = await _databaseHelper.database;
    final id = await db.insert('items', item.toMap());
    return id;
  }

  Future<List<ItemModel>> getAllItems() async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'items',
      orderBy: 'name ASC',
    );

    return List.generate(maps.length, (i) {
      return ItemModel.fromMap(maps[i]);
    });
  }

  Future<ItemModel?> getItemById(int id) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'items',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return ItemModel.fromMap(maps.first);
    }
    return null;
  }

  Future<String> getItemName(int id) async {
    final item = await getItemById(id);
    return item?.name ?? 'Unknown Item';
  }

  Future<int> updateItem(ItemModel item) async {
    final db = await _databaseHelper.database;
    return await db.update(
      'items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> updateStock(int itemId, int quantityChange) async {
    final item = await getItemById(itemId);
    if (item == null) return 0;

    final newStock = item.stock + quantityChange;
    final updatedItem = ItemModel(
      id: item.id,
      name: item.name,
      description: item.description,
      price: item.price,
      stock: newStock,
      createdAt: item.createdAt,
    );

    return await updateItem(updatedItem);
  }

  Future<int> deleteItem(int id) async {
    final db = await _databaseHelper.database;
    return await db.delete('items', where: 'id = ?', whereArgs: [id]);
  }
}
