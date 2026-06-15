// lib/data/dao/stock_dao.dart

import 'package:sqflite/sqflite.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/models/stock_item.dart';
import '../database/database_helper.dart';

class StockDao {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<int> insertItem(StockItem item) async {
    final db = await _dbHelper.database;
    return await db.insert(
      AppConstants.tableName,
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.fail, // Fail on SKU duplicate
    );
  }

  Future<List<StockItem>> getAllItems() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      AppConstants.tableName,
      orderBy: 'name ASC',
    );
    return maps.map((map) => StockItem.fromMap(map)).toList();
  }

  Future<StockItem?> getItemById(int id) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      AppConstants.tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return StockItem.fromMap(maps.first);
  }

  Future<int> updateItem(StockItem item) async {
    final db = await _dbHelper.database;
    return await db.update(
      AppConstants.tableName,
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> deleteItem(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      AppConstants.tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<StockItem>> searchItems(String query) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      AppConstants.tableName,
      where: 'name LIKE ? OR sku LIKE ? OR description LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
      orderBy: 'name ASC',
    );
    return maps.map((map) => StockItem.fromMap(map)).toList();
  }

  Future<List<StockItem>> getItemsByCategory(String category) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      AppConstants.tableName,
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'name ASC',
    );
    return maps.map((map) => StockItem.fromMap(map)).toList();
  }

  Future<List<StockItem>> getLowStockItems() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      AppConstants.tableName,
      where: 'quantity <= low_stock_threshold',
      orderBy: 'quantity ASC',
    );
    return maps.map((map) => StockItem.fromMap(map)).toList();
  }

  Future<int> getTotalCount() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('SELECT COUNT(*) FROM ${AppConstants.tableName}');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> getLowStockCount() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM ${AppConstants.tableName} WHERE quantity <= low_stock_threshold'
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> getOutOfStockCount() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM ${AppConstants.tableName} WHERE quantity <= 0'
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<double> getTotalValuation() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      'SELECT SUM(price * quantity) as total_val FROM ${AppConstants.tableName}'
    );
    if (result.isEmpty || result.first['total_val'] == null) return 0.0;
    return (result.first['total_val'] as num).toDouble();
  }

  Future<int> getCategoriesCount() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(DISTINCT category) FROM ${AppConstants.tableName}'
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }
}
