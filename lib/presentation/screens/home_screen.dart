// lib/presentation/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../theme/app_theme.dart';
import '../state/stock_provider.dart';
import '../widgets/stat_card.dart';
import '../widgets/stock_item_card.dart';
import '../widgets/loading_widget.dart';
import '../widgets/empty_state_widget.dart';
import '../../navigation/app_drawer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StockProvider>().loadItems();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stock Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.inventory_rounded),
            tooltip: 'Stock List',
            onPressed: () =>
                Navigator.pushNamed(context, AppConstants.routeStockList)
                    .then((_) =>
                        context.read<StockProvider>().loadItems()),
          ),
        ],
      ),
      drawer: const AppDrawer(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            Navigator.pushNamed(context, AppConstants.routeAddEditItem)
                .then((_) => context.read<StockProvider>().loadItems()),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Item'),
      ),
      body: Consumer<StockProvider>(
        builder: (context, provider, _) {
          return RefreshIndicator(
            onRefresh: provider.loadItems,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hero Banner
                  _buildHero(context),
                  const SizedBox(height: 24),

                  // Stats
                  const Text('Overview',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.onSurfaceLight)),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.6,
                    children: [
                      StatCard(
                        label: 'Total Items',
                        value: '${provider.totalCount}',
                        icon: Icons.inventory_2_rounded,
                        color: AppTheme.primary,
                      ),
                      StatCard(
                        label: 'Total Value',
                        value:
                            '₺${provider.totalValuation.toStringAsFixed(0)}',
                        icon: Icons.account_balance_wallet_rounded,
                        color: AppTheme.accent,
                      ),
                      StatCard(
                        label: 'Low Stock',
                        value: '${provider.lowStockCount}',
                        icon: Icons.warning_amber_rounded,
                        color: AppTheme.warning,
                      ),
                      StatCard(
                        label: 'Out of Stock',
                        value: '${provider.outOfStockCount}',
                        icon: Icons.remove_circle_rounded,
                        color: AppTheme.error,
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // Low stock items
                  Row(
                    children: [
                      const Text('Low Stock Alerts',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.onSurfaceLight)),
                      const Spacer(),
                      if (provider.lowStockCount > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.warning.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${provider.lowStockCount}',
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.warning),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (provider.isLoading)
                    const LoadingWidget(message: 'Loading...')
                  else
                    _buildLowStockSection(provider),

                  const SizedBox(height: 80),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHero(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.primary, AppTheme.primaryDark],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.inventory_2_rounded,
                    color: Colors.white, size: 28),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Stock Tracker',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Stock Tracking Panel',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () =>
                Navigator.pushNamed(context, AppConstants.routeStockList)
                    .then((_) =>
                        context.read<StockProvider>().loadItems()),
            icon: const Icon(Icons.list_alt_rounded, size: 18),
            label: const Text('View Full Stock'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppTheme.primary,
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              textStyle: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w700),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLowStockSection(StockProvider provider) {
    final lowItems =
        provider.items.where((i) => i.isLowStock).toList();

    if (lowItems.isEmpty) {
      return const EmptyStateWidget(
        title: 'All Items in Stock!',
        message: 'There are currently no items with low stock alerts.',
        icon: Icons.check_circle_rounded,
      );
    }

    return Column(
      children: lowItems
          .map((item) => StockItemCard(
                item: item,
                onTap: () => Navigator.pushNamed(
                  context,
                  AppConstants.routeItemDetail,
                  arguments: item,
                ).then((_) =>
                    context.read<StockProvider>().loadItems()),
                onIncrement: () =>
                    context.read<StockProvider>().incrementStock(item),
                onDecrement: () =>
                    context.read<StockProvider>().decrementStock(item),
              ))
          .toList(),
    );
  }
}
