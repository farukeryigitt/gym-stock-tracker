// lib/navigation/app_routes.dart

import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../domain/models/stock_item.dart';
import '../presentation/screens/home_screen.dart';
import '../presentation/screens/stock_list_screen.dart';
import '../presentation/screens/add_edit_item_screen.dart';
import '../presentation/screens/item_detail_screen.dart';

class AppRoutes {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppConstants.routeHome:
        return MaterialPageRoute(builder: (_) => const HomeScreen());

      case AppConstants.routeStockList:
        return MaterialPageRoute(builder: (_) => const StockListScreen());

      case AppConstants.routeAddEditItem:
        final item = settings.arguments as StockItem?;
        return MaterialPageRoute(
            builder: (_) => AddEditItemScreen(item: item));

      case AppConstants.routeItemDetail:
        final item = settings.arguments as StockItem;
        return MaterialPageRoute(
            builder: (_) => ItemDetailScreen(item: item));

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Page Not Found')),
            body: const Center(child: Text('Route not found')),
          ),
        );
    }
  }
}
