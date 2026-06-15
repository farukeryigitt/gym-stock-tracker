// lib/data/repositories/stock_repository_impl.dart

import '../../domain/models/stock_item.dart';
import '../../domain/repositories/stock_repository.dart';
import '../dao/stock_dao.dart';

class StockRepositoryImpl implements StockRepository {
  final StockDao _dao;

  StockRepositoryImpl({StockDao? dao}) : _dao = dao ?? StockDao();

  @override
  Future<int> addItem(StockItem item) => _dao.insertItem(item);

  @override
  Future<int> editItem(StockItem item) => _dao.updateItem(item);

  @override
  Future<List<StockItem>> fetchByCategory(String category) => _dao.getItemsByCategory(category);

  @override
  Future<StockItem?> fetchItemById(int id) => _dao.getItemById(id);

  @override
  Future<List<StockItem>> fetchItems() => _dao.getAllItems();

  @override
  Future<List<StockItem>> fetchLowStock() => _dao.getLowStockItems();

  @override
  Future<int> getCategoriesCount() => _dao.getCategoriesCount();

  @override
  Future<int> getLowStockCount() => _dao.getLowStockCount();

  @override
  Future<int> getOutOfStockCount() => _dao.getOutOfStockCount();

  @override
  Future<int> getTotalCount() => _dao.getTotalCount();

  @override
  Future<double> getTotalValuation() => _dao.getTotalValuation();

  @override
  Future<int> removeItem(int id) => _dao.deleteItem(id);

  @override
  Future<List<StockItem>> searchItems(String query) => _dao.searchItems(query);
}
