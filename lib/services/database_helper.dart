import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user.dart';
import '../models/order_history.dart';
import '../models/menu_item.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();

  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initializeDatabase();
    return _database!;
  }

  Future<Database> _initializeDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'cafe_app.db');

    return await openDatabase(
      path,
      version: 5,
      onCreate: _createTables,
      onUpgrade: _upgradeTables,
    );
  }

  Future<void> _createTables(Database db, int version) async {
    // Create users table
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        role TEXT NOT NULL,
        business_name TEXT NOT NULL DEFAULT 'Kalkulator Menu',
        created_at TEXT NOT NULL
      )
    ''');

    // Create categories table
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT UNIQUE NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // Seed some default categories
    final now = DateTime.now().toIso8601String();
    final defaultCategories = ['Semua', 'Kopi', 'Non-Kopi', 'Makanan', 'Snack'];
    for (final c in defaultCategories) {
      await db.insert('categories', {'name': c, 'created_at': now});
    }

    // Create menu table (category stored as TEXT name)
    await db.execute('''
      CREATE TABLE menu (
        db_id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        id TEXT NOT NULL,
        name TEXT NOT NULL,
        price INTEGER NOT NULL,
        category TEXT NOT NULL,
        image_path TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id),
        UNIQUE(user_id, id)
      )
    ''');

    // Create order_history table
    await db.execute('''
      CREATE TABLE order_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        items TEXT NOT NULL,
        subtotal INTEGER NOT NULL,
        tax INTEGER NOT NULL,
        total INTEGER NOT NULL,
        order_date TEXT NOT NULL,
        customer_name TEXT,
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    ''');
  }

  Future<void> _upgradeTables(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      // Create menu table if upgrading from version 1
      await db.execute('''
        CREATE TABLE IF NOT EXISTS menu (
          db_id INTEGER PRIMARY KEY AUTOINCREMENT,
          id TEXT UNIQUE NOT NULL,
          name TEXT NOT NULL,
          price INTEGER NOT NULL,
          category INTEGER NOT NULL,
          image_path TEXT,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )
      ''');
    }

    if (oldVersion < 3) {
      await db.execute(
        "ALTER TABLE users ADD COLUMN business_name TEXT NOT NULL DEFAULT 'Kalkulator Menu'",
      );
    }

    if (oldVersion < 4) {
      await db.execute('ALTER TABLE menu ADD COLUMN user_id INTEGER');
      await db.execute('ALTER TABLE order_history ADD COLUMN user_id INTEGER');
    }

    // Migration to version 5: add categories table and migrate menu.category to TEXT
    if (oldVersion < 5) {
      // Create categories table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS categories (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT UNIQUE NOT NULL,
          created_at TEXT NOT NULL
        )
      ''');

      // Seed default categories if table empty
      final countRes = await db.rawQuery(
        'SELECT COUNT(*) as count FROM categories',
      );
      final count = countRes.first['count'] as int? ?? 0;
      if (count == 0) {
        final now = DateTime.now().toIso8601String();
        final defaultCategories = [
          'Semua',
          'Kopi',
          'Non-Kopi',
          'Makanan',
          'Snack',
        ];
        for (final c in defaultCategories) {
          await db.insert('categories', {'name': c, 'created_at': now});
        }
      }

      // If menu table exists and category is not TEXT, migrate values
      // Create new menu table with category TEXT
      await db.execute('''
        CREATE TABLE IF NOT EXISTS menu_new (
          db_id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id INTEGER,
          id TEXT NOT NULL,
          name TEXT NOT NULL,
          price INTEGER NOT NULL,
          category TEXT NOT NULL,
          image_path TEXT,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL,
          FOREIGN KEY (user_id) REFERENCES users(id),
          UNIQUE(user_id, id)
        )
      ''');

      // Copy data mapping integer categories to names where possible
      await db.execute('''
        INSERT OR IGNORE INTO menu_new (db_id, user_id, id, name, price, category, image_path, created_at, updated_at)
        SELECT db_id, user_id, id, name, price,
          CASE
            WHEN typeof(category) = 'integer' AND category = 0 THEN 'Semua'
            WHEN typeof(category) = 'integer' AND category = 1 THEN 'Kopi'
            WHEN typeof(category) = 'integer' AND category = 2 THEN 'Non-Kopi'
            WHEN typeof(category) = 'integer' AND category = 3 THEN 'Makanan'
            WHEN typeof(category) = 'integer' AND category = 4 THEN 'Snack'
            ELSE category
          END as category,
          image_path, created_at, updated_at
        FROM menu;
      ''');

      // Replace old menu
      await db.execute('DROP TABLE IF EXISTS menu');
      await db.execute('ALTER TABLE menu_new RENAME TO menu');
    }
  }

  // User operations
  Future<int> insertUser(User user) async {
    final db = await database;
    return await db.insert('users', user.toMap());
  }

  Future<User?> getUserByEmail(String email) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );

    if (result.isNotEmpty) {
      return User.fromMap(result.first);
    }
    return null;
  }

  Future<List<User>> getAllUsers() async {
    final db = await database;
    final result = await db.query('users');
    return result.map((map) => User.fromMap(map)).toList();
  }

  // Category operations
  Future<int> insertCategory(String name) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    return await db.insert('categories', {'name': name, 'created_at': now});
  }

  Future<List<String>> getAllCategories() async {
    final db = await database;
    final result = await db.query('categories', orderBy: 'name');
    return result.map((m) => m['name'] as String).toList();
  }

  Future<int?> getCategoryIdByName(String name) async {
    final db = await database;
    final res = await db.query(
      'categories',
      where: 'name = ?',
      whereArgs: [name],
    );
    if (res.isNotEmpty) return res.first['id'] as int;
    return null;
  }

  Future<int> updateCategory(String oldName, String newName) async {
    final db = await database;
    // Update categories table
    final res = await db.update(
      'categories',
      {'name': newName},
      where: 'name = ?',
      whereArgs: [oldName],
    );
    // Also update any menu items that referenced the old category
    await db.update(
      'menu',
      {'category': newName},
      where: 'category = ?',
      whereArgs: [oldName],
    );
    return res;
  }

  Future<int> deleteCategory(String name, {String replacement = ''}) async {
    final db = await database;
    // Update menu items to use replacement (default empty string)
    await db.update(
      'menu',
      {'category': replacement},
      where: 'category = ?',
      whereArgs: [name],
    );
    // Delete category
    return await db.delete('categories', where: 'name = ?', whereArgs: [name]);
  }

  // Menu operations
  Future<int> insertMenu(MenuItem item) async {
    final db = await database;
    return await db.insert('menu', item.toMap());
  }

  Future<List<MenuItem>> getAllMenuItems({int? userId}) async {
    final db = await database;
    final result = await db.query(
      'menu',
      where: userId == null ? null : 'user_id = ?',
      whereArgs: userId == null ? null : [userId],
      orderBy: 'category, name',
    );
    return result.map((map) => MenuItem.fromMap(map)).toList();
  }

  Future<MenuItem?> getMenuItemById(String id, {int? userId}) async {
    final db = await database;
    final result = await db.query(
      'menu',
      where: userId == null ? 'id = ?' : 'id = ? AND user_id = ?',
      whereArgs: userId == null ? [id] : [id, userId],
    );

    if (result.isNotEmpty) {
      return MenuItem.fromMap(result.first);
    }
    return null;
  }

  Future<List<MenuItem>> getMenuItemsByCategory(
    int category, {
    int? userId,
  }) async {
    final db = await database;
    final result = await db.query(
      'menu',
      where: userId == null ? 'category = ?' : 'category = ? AND user_id = ?',
      whereArgs: userId == null ? [category] : [category, userId],
      orderBy: 'name',
    );
    return result.map((map) => MenuItem.fromMap(map)).toList();
  }

  Future<int> updateMenu(MenuItem item) async {
    final db = await database;
    final updatedItem = item.copyWith(updatedAt: DateTime.now());
    return await db.update(
      'menu',
      updatedItem.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> deleteMenu(String itemId) async {
    final db = await database;
    return await db.delete('menu', where: 'id = ?', whereArgs: [itemId]);
  }

  Future<int> getMenuCount({int? userId}) async {
    final db = await database;
    final result = userId == null
        ? await db.rawQuery('SELECT COUNT(*) as count FROM menu')
        : await db.rawQuery(
            'SELECT COUNT(*) as count FROM menu WHERE user_id = ?',
            [userId],
          );
    return result.first['count'] as int;
  }

  // Order history operations
  Future<int> insertOrderHistory(OrderHistory order) async {
    final db = await database;
    return await db.insert('order_history', order.toMap());
  }

  Future<List<OrderHistory>> getOrderHistory({
    int limit = 100,
    int? userId,
  }) async {
    final db = await database;
    final result = await db.query(
      'order_history',
      where: userId == null ? null : 'user_id = ?',
      whereArgs: userId == null ? null : [userId],
      orderBy: 'order_date DESC',
      limit: limit,
    );
    return result.map((map) => OrderHistory.fromMap(map)).toList();
  }

  Future<List<OrderHistory>> getOrderHistoryByDate(
    DateTime date, {
    int? userId,
  }) async {
    final db = await database;
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final result = await db.query(
      'order_history',
      where: userId == null
          ? 'order_date >= ? AND order_date < ?'
          : 'order_date >= ? AND order_date < ? AND user_id = ?',
      whereArgs: userId == null
          ? [startOfDay.toIso8601String(), endOfDay.toIso8601String()]
          : [startOfDay.toIso8601String(), endOfDay.toIso8601String(), userId],
      orderBy: 'order_date DESC',
    );

    return result.map((map) => OrderHistory.fromMap(map)).toList();
  }

  Future<void> deleteDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'cafe_app.db');
    await databaseFactory.deleteDatabase(path);
    _database = null;
  }
}
