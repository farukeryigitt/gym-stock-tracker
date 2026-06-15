// lib/core/constants/app_constants.dart

class AppConstants {
  // Database
  static const String dbName = 'stock_tracker_app.db';
  static const String tableName = 'stock_items';
  static const int dbVersion = 1;

  // Categories
  static const List<String> categories = [
    'Electronics',
    'Clothing',
    'Groceries',
    'Home & Kitchen',
    'Sports & Outdoors',
    'Books & Stationary',
    'Beauty & Personal Care',
    'Other',
  ];

  // Route Names
  static const String routeHome = '/';
  static const String routeStockList = '/stock-list';
  static const String routeAddEditItem = '/add-edit-item';
  static const String routeItemDetail = '/item-detail';
}
