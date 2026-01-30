import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  factory DatabaseHelper() => _instance;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'aqore_sales_book.db');
    return await openDatabase(path, version: 1, onCreate: _createDatabase);
  }

  Future<void> _createDatabase(Database db, int version) async {
    // Create suppliers table
    await db.execute('''
CREATE TABLE suppliers (
id INTEGER PRIMARY KEY AUTOINCREMENT,
name TEXT NOT NULL,
email TEXT,
phone TEXT,
address TEXT,
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
)
''');
    // Create items table
    await db.execute('''
  CREATE TABLE items (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    description TEXT,
    price REAL NOT NULL,
    stock INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
  )
''');

    // Create purchase_orders table
    await db.execute('''
  CREATE TABLE purchase_orders (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    supplier_id INTEGER NOT NULL,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status TEXT NOT NULL DEFAULT 'pending',
    total_amount REAL NOT NULL,
    total_items INTEGER NOT NULL,
    FOREIGN KEY (supplier_id) REFERENCES suppliers (id)
  )
''');

    // Create purchase_order_items table
    await db.execute('''
  CREATE TABLE purchase_order_items (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    purchase_order_id INTEGER NOT NULL,
    item_id INTEGER NOT NULL,
    quantity REAL NOT NULL,
    price REAL NOT NULL,
    total REAL NOT NULL,
    FOREIGN KEY (purchase_order_id) REFERENCES purchase_orders (id),
    FOREIGN KEY (item_id) REFERENCES items (id)
  )
''');

    // Create receipts table
    await db.execute('''
  CREATE TABLE receipts (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    supplier_id INTEGER NOT NULL,
    receipt_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    total_amount REAL NOT NULL,
    purchase_order_ids TEXT NOT NULL,
    FOREIGN KEY (supplier_id) REFERENCES suppliers (id)
  )
''');

    // Insert sample data
    await _insertSampleData(db);
  }

  Future<void> _insertSampleData(Database db) async {
    // Insert sample suppliers
    await db.insert('suppliers', {
      'name': 'John Doe',
      'email': 'john@example.com',
      'phone': '555-0101',
      'address': '123 Maple St',
    });
    await db.insert('suppliers', {
      'name': 'Jane Smith',
      'email': 'jane@example.com',
      'phone': '555-0102',
      'address': '456 Oak Ave',
    });

    // Insert sample items
    await db.insert('items', {
      'name': 'Apple',
      'description': 'Fresh apples from Himalayas',
      'price': 150.00,
      'stock': 100,
    });

    await db.insert('items', {
      'name': 'Orange',
      'description': 'Fresh oranges from hills',
      'price': 80.00,
      'stock': 150,
    });
  }
}
