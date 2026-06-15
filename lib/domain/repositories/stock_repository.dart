// lib/domain/repositories/stock_repository.dart

import '../models/stock_item.dart';

abstract class StockRepository {
  Future<List<StockItem>> fetchItems();
  Future<StockItem?> fetchItemById(int id);
  Future<int> addItem(StockItem item);
  Future<int> editItem(StockItem item);
  Future<int> removeItem(int id);
  Future<List<StockItem>> searchItems(String query);
  Future<List<StockItem>> fetchByCategory(String category);
  Future<List<StockItem>> fetchLowStock();
  Future<int> getTotalCount();
  Future<int> getLowStockCount();
  Future<int> getOutOfStockCount();
  Future<double> getTotalValuation();
  Future<int> getCategoriesCount();
}
