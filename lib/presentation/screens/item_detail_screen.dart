// lib/presentation/screens/item_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/date_utils.dart';
import '../../domain/models/stock_item.dart';
import '../state/stock_provider.dart';
import '../../theme/app_theme.dart';

class ItemDetailScreen extends StatefulWidget {
  final StockItem item;
  const ItemDetailScreen({super.key, required this.item});

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  late StockItem _item;

  @override
  void initState() {
    super.initState();
    _item = widget.item;
  }

  Future<void> _increment() async {
    final prov = context.read<StockProvider>();
    await prov.incrementStock(_item);
    if (mounted) {
      final fresh = prov.items.firstWhere(
        (e) => e.id == _item.id,
        orElse: () => _item,
      );
      setState(() => _item = fresh);
    }
  }

  Future<void> _decrement() async {
    if (_item.quantity <= 0) return;
    final prov = context.read<StockProvider>();
    await prov.decrementStock(_item);
    if (mounted) {
      final fresh = prov.items.firstWhere(
        (e) => e.id == _item.id,
        orElse: () => _item,
      );
      setState(() => _item = fresh);
    }
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Item'),
        content:
            const Text('Are you sure you want to delete this item? This action cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      final success =
          await context.read<StockProvider>().deleteItem(_item.id!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(success ? 'Item deleted' : 'Deletion failed'),
          backgroundColor: success ? AppTheme.accent : AppTheme.error,
        ));
        Navigator.pop(context, true);
      }
    }
  }

  void _edit() {
    Navigator.pushNamed(context, AppConstants.routeAddEditItem,
            arguments: _item)
        .then((res) {
      if (res == true && mounted) {
        final fresh = context.read<StockProvider>().items.firstWhere(
              (e) => e.id == _item.id,
              orElse: () => _item,
            );
        setState(() => _item = fresh);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final catColor = AppTheme.categoryColor(_item.category);
    final stockColor = _item.isOutOfStock
        ? AppTheme.error
        : _item.isLowStock
            ? AppTheme.warning
            : AppTheme.success;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Item Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_rounded),
            tooltip: 'Edit',
            onPressed: _edit,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            tooltip: 'Delete',
            onPressed: _delete,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top hero card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    catColor.withValues(alpha: 0.15),
                    catColor.withValues(alpha: 0.03)
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: catColor.withValues(alpha: 0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: catColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _item.category,
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: catColor),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: stockColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _item.isOutOfStock
                              ? 'Out of Stock'
                              : _item.isLowStock
                                  ? 'Low Stock'
                                  : 'In Stock',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: stockColor),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _item.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.onSurfaceLight,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'SKU: ${_item.sku}',
                    style: const TextStyle(
                        fontSize: 13, color: AppTheme.subtleText),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Stock quantity adjuster
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.surfaceLight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: AppTheme.dividerColor),
                boxShadow: const [
                  BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, 2))
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    'Stock Quantity',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.subtleText),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _qtyButton(
                        Icons.remove_rounded,
                        AppTheme.error,
                        _item.quantity > 0 ? _decrement : null,
                      ),
                      const SizedBox(width: 24),
                      Column(
                        children: [
                          Text(
                            '${_item.quantity}',
                            style: TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.w900,
                              color: stockColor,
                              height: 1,
                            ),
                          ),
                          const Text('pcs',
                              style: TextStyle(
                                  color: AppTheme.subtleText,
                                  fontSize: 13)),
                        ],
                      ),
                      const SizedBox(width: 24),
                      _qtyButton(
                          Icons.add_rounded, AppTheme.accent, _increment),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Low stock threshold: ${_item.lowStockThreshold} pcs',
                    style: const TextStyle(
                        fontSize: 12, color: AppTheme.subtleText),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Info cards
            Row(
              children: [
                Expanded(
                  child: _infoCard(
                    'Unit Price',
                    '₺${_item.price.toStringAsFixed(2)}',
                    Icons.attach_money_rounded,
                    AppTheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _infoCard(
                    'Total Value',
                    '₺${(_item.price * _item.quantity).toStringAsFixed(2)}',
                    Icons.account_balance_wallet_rounded,
                    AppTheme.accent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Description
            const Text(
              'Description',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.subtleText),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surfaceLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.dividerColor),
              ),
              child: SelectableText(
                _item.description,
                style: const TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: AppTheme.onSurfaceLight),
              ),
            ),
            const SizedBox(height: 16),

            // Timestamps
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.backgroundLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _dateRow(Icons.calendar_month_rounded,
                      'Created', _item.createdAt),
                  if (_item.updatedAt != null)
                    _dateRow(Icons.history_rounded,
                        'Updated', _item.updatedAt!),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _qtyButton(
      IconData icon, Color color, VoidCallback? onPressed) {
    return Material(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 52,
          height: 52,
          alignment: Alignment.center,
          child: Icon(icon, color: onPressed != null ? color : Colors.grey, size: 26),
        ),
      ),
    );
  }

  Widget _infoCard(
      String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.w800, color: color),
          ),
          Text(label,
              style: const TextStyle(
                  fontSize: 12, color: AppTheme.subtleText)),
        ],
      ),
    );
  }

  Widget _dateRow(IconData icon, String label, DateTime date) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 15, color: AppTheme.subtleText),
          const SizedBox(width: 8),
          Text('$label: ',
              style: const TextStyle(
                  fontSize: 12, color: AppTheme.subtleText)),
          Text(
            AppDateUtils.formatDisplay(date),
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.onSurfaceLight),
          ),
        ],
      ),
    );
  }
}
