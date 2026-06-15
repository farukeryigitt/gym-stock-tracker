// lib/presentation/state/stock_provider.dart

import 'package:flutter/foundation.dart';
import '../../domain/models/stock_item.dart';
import '../../domain/repositories/stock_repository.dart';
import '../../data/repositories/stock_repository_impl.dart';

class StockProvider extends ChangeNotifier {
  final StockRepository _repository;

  StockProvider({StockRepository? repository})
      : _repository = repository ?? StockRepositoryImpl();

  List<StockItem> _items = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Dashboard stats
  int _totalCount = 0;
  int _lowStockCount = 0;
  int _outOfStockCount = 0;
  double _totalValuation = 0.0;
  int _categoriesCount = 0;

  // Getters
  List<StockItem> get items => _items;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get totalCount => _totalCount;
  int get lowStockCount => _lowStockCount;
  int get outOfStockCount => _outOfStockCount;
  double get totalValuation => _totalValuation;
  int get categoriesCount => _categoriesCount;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? msg) {
    _errorMessage = msg;
    notifyListeners();
  }

  Future<void> loadItems() async {
    _setLoading(true);
    _setError(null);
    try {
      _items = await _repository.fetchItems();
      await _refreshStats();
    } catch (e) {
      _setError('Failed to load items: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> addItem(StockItem item) async {
    try {
      await _repository.addItem(item);
      await loadItems();
      return true;
    } catch (e) {
      _setError('Failed to add item: $e');
      return false;
    }
  }

  Future<bool> editItem(StockItem item) async {
    try {
      await _repository.editItem(item);
      await loadItems();
      return true;
    } catch (e) {
      _setError('Failed to update item: $e');
      return false;
    }
  }

  Future<bool> deleteItem(int id) async {
    try {
      await _repository.removeItem(id);
      await loadItems();
      return true;
    } catch (e) {
      _setError('Failed to delete item: $e');
      return false;
    }
  }

  Future<void> searchItems(String query) async {
    if (query.trim().isEmpty) {
      await loadItems();
      return;
    }
    _setLoading(true);
    try {
      _items = await _repository.searchItems(query.trim());
    } catch (e) {
      _setError('Search failed: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> filterByCategory(String? category) async {
    if (category == null || category == 'All') {
      await loadItems();
      return;
    }
    _setLoading(true);
    try {
      _items = await _repository.fetchByCategory(category);
    } catch (e) {
      _setError('Filter failed: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> filterLowStock() async {
    _setLoading(true);
    try {
      _items = await _repository.fetchLowStock();
    } catch (e) {
      _setError('Low stock filter failed: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> incrementStock(StockItem item) async {
    final updated = item.copyWith(
      quantity: item.quantity + 1,
      updatedAt: DateTime.now(),
    );
    return editItem(updated);
  }

  Future<bool> decrementStock(StockItem item) async {
    if (item.quantity <= 0) return false;
    final updated = item.copyWith(
      quantity: item.quantity - 1,
      updatedAt: DateTime.now(),
    );
    return editItem(updated);
  }

  Future<void> _refreshStats() async {
    _totalCount = await _repository.getTotalCount();
    _lowStockCount = await _repository.getLowStockCount();
    _outOfStockCount = await _repository.getOutOfStockCount();
    _totalValuation = await _repository.getTotalValuation();
    _categoriesCount = await _repository.getCategoriesCount();
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
