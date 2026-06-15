// test/widget_test.dart


import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:layout_learning_studio/app.dart';
import 'package:layout_learning_studio/domain/models/stock_item.dart';
import 'package:layout_learning_studio/domain/repositories/stock_repository.dart';
import 'package:layout_learning_studio/presentation/state/stock_provider.dart';

class FakeStockRepository implements StockRepository {
  @override
  Future<int> addItem(StockItem item) async => 1;
  @override
  Future<int> editItem(StockItem item) async => 1;
  @override
  Future<List<StockItem>> fetchByCategory(String category) async => [];
  @override
  Future<StockItem?> fetchItemById(int id) async => null;
  @override
  Future<List<StockItem>> fetchItems() async => [];
  @override
  Future<List<StockItem>> fetchLowStock() async => [];
  @override
  Future<int> getCategoriesCount() async => 0;
  @override
  Future<int> getLowStockCount() async => 0;
  @override
  Future<int> getOutOfStockCount() async => 0;
  @override
  Future<int> getTotalCount() async => 0;
  @override
  Future<double> getTotalValuation() async => 0.0;
  @override
  Future<int> removeItem(int id) async => 1;
  @override
  Future<List<StockItem>> searchItems(String query) async => [];
}

void main() {
  testWidgets('App smoke test — home dashboard renders', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => StockProvider(repository: FakeStockRepository()),
          ),
        ],
        child: const MyApp(),
      ),
    );

    await tester.pumpAndSettle();

    // Title should be visible in AppBar or somewhere on screen
    expect(find.text('Stock Tracker'), findsWidgets);
  });
}
