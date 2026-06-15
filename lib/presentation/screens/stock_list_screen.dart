// lib/presentation/screens/stock_list_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../state/stock_provider.dart';
import '../widgets/stock_item_card.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/loading_widget.dart';
import '../../domain/models/stock_item.dart';
import '../../theme/app_theme.dart';
import '../../navigation/app_drawer.dart';

class StockListScreen extends StatefulWidget {
  const StockListScreen({super.key});

  @override
  State<StockListScreen> createState() => _StockListScreenState();
}

class _StockListScreenState extends State<StockListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  bool _showLowStockOnly = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StockProvider>().loadItems();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String value) =>
      context.read<StockProvider>().searchItems(value);

  void _clearSearch() {
    _searchController.clear();
    context.read<StockProvider>().loadItems();
  }

  void _selectCategory(String cat) {
    setState(() {
      _selectedCategory = cat;
      _showLowStockOnly = false;
    });
    context.read<StockProvider>().filterByCategory(cat);
  }

  void _toggleLowStock() {
    setState(() {
      _showLowStockOnly = !_showLowStockOnly;
      _selectedCategory = 'All';
    });
    if (_showLowStockOnly) {
      context.read<StockProvider>().filterLowStock();
    } else {
      context.read<StockProvider>().loadItems();
    }
  }

  Future<void> _delete(BuildContext ctx, StockItem item) async {
    final ok = await showDialog<bool>(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('Delete Item'),
        content:
            Text('Are you sure you want to delete "${item.name}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: TextButton.styleFrom(foregroundColor: AppTheme.error),
              child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true && mounted) {
      final success =
          await context.read<StockProvider>().deleteItem(item.id!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
              success ? '${item.name} deleted' : 'Deletion failed'),
          backgroundColor: success ? AppTheme.accent : AppTheme.error,
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stock List')),
      drawer: const AppDrawer(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            Navigator.pushNamed(context, AppConstants.routeAddEditItem)
                .then((_) => context.read<StockProvider>().loadItems()),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Item'),
      ),
      body: Column(
        children: [
          // Search + Filters header
          Container(
            color: AppTheme.backgroundLight,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: _onSearch,
                  decoration: InputDecoration(
                    hintText: 'Search by item name, SKU, or description...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: _clearSearch,
                          )
                        : null,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _chip('All', 'All', AppTheme.primary),
                      _chip('low_stock', 'Low Stock', AppTheme.warning,
                          isSpecial: true),
                      ...AppConstants.categories.map((c) => _chip(
                          c, c, AppTheme.categoryColor(c))),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: Consumer<StockProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) {
                  return const LoadingWidget(message: 'Loading stock...');
                }
                if (provider.errorMessage != null) {
                  return EmptyStateWidget(
                    title: 'An error occurred',
                    message: provider.errorMessage!,
                    icon: Icons.error_outline_rounded,
                    actionLabel: 'Try Again',
                    onAction: provider.loadItems,
                  );
                }
                if (provider.items.isEmpty) {
                  return EmptyStateWidget(
                    title: _showLowStockOnly
                        ? 'No Low Stock!'
                        : _searchController.text.isNotEmpty
                            ? 'No Results Found'
                            : 'No Items Yet',
                    message: _showLowStockOnly
                        ? 'All items are at sufficient stock levels.'
                        : _searchController.text.isNotEmpty
                            ? 'Try different keywords.'
                            : 'Click the + button to add your first item.',
                    icon: _showLowStockOnly
                        ? Icons.check_circle_rounded
                        : Icons.inventory_2_outlined,
                    actionLabel: _searchController.text.isNotEmpty
                        ? 'Clear Search'
                        : 'Add Item',
                    onAction: _searchController.text.isNotEmpty
                        ? _clearSearch
                        : () => Navigator.pushNamed(
                            context, AppConstants.routeAddEditItem),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 90),
                  itemCount: provider.items.length,
                  itemBuilder: (context, i) {
                    final item = provider.items[i];
                    return StockItemCard(
                      item: item,
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppConstants.routeItemDetail,
                        arguments: item,
                      ).then((_) =>
                          context.read<StockProvider>().loadItems()),
                      onEdit: () => Navigator.pushNamed(
                        context,
                        AppConstants.routeAddEditItem,
                        arguments: item,
                      ).then((_) =>
                          context.read<StockProvider>().loadItems()),
                      onDelete: () => _delete(context, item),
                      onIncrement: () =>
                          context.read<StockProvider>().incrementStock(item),
                      onDecrement: () =>
                          context.read<StockProvider>().decrementStock(item),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String value, String label, Color color,
      {bool isSpecial = false}) {
    final bool isSelected = isSpecial
        ? _showLowStockOnly
        : (_selectedCategory == value && !_showLowStockOnly);

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        selected: isSelected,
        label: Text(label),
        labelStyle: TextStyle(
          fontSize: 11,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color: isSelected ? Colors.white : AppTheme.onSurfaceLight,
        ),
        backgroundColor: Colors.transparent,
        selectedColor: color,
        shape: StadiumBorder(
          side: BorderSide(
              color: isSelected
                  ? Colors.transparent
                  : AppTheme.subtleText.withValues(alpha: 0.25)),
        ),
        showCheckmark: false,
        onSelected: (_) =>
            isSpecial ? _toggleLowStock() : _selectCategory(value),
      ),
    );
  }
}
