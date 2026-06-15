// lib/presentation/widgets/stock_item_card.dart

import 'package:flutter/material.dart';
import '../../domain/models/stock_item.dart';
import '../../theme/app_theme.dart';
import '../../core/utils/date_utils.dart';

class StockItemCard extends StatelessWidget {
  final StockItem item;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;

  const StockItemCard({
    super.key,
    required this.item,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.onIncrement,
    this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    final catColor = AppTheme.categoryColor(item.category);
    final stockColor = item.isOutOfStock
        ? AppTheme.error
        : item.isLowStock
            ? AppTheme.warning
            : AppTheme.success;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row: category badge + stock status
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: catColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      item.category,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: catColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Stock status badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: stockColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          item.isOutOfStock
                              ? Icons.remove_circle_outline_rounded
                              : item.isLowStock
                                  ? Icons.warning_amber_rounded
                                  : Icons.check_circle_outline_rounded,
                          size: 12,
                          color: stockColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          item.isOutOfStock
                              ? 'Out of Stock'
                              : item.isLowStock
                                  ? 'Low Stock'
                                  : 'In Stock',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: stockColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  // Quick action buttons
                  if (onDecrement != null)
                    _iconBtn(Icons.remove_rounded, AppTheme.subtleText,
                        onDecrement!),
                  if (onIncrement != null)
                    _iconBtn(
                        Icons.add_rounded, AppTheme.accent, onIncrement!),
                ],
              ),
              const SizedBox(height: 10),

              // Product name & SKU
              Text(
                item.name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.onSurfaceLight,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3),
              Text(
                'SKU: ${item.sku}',
                style: const TextStyle(
                    fontSize: 12, color: AppTheme.subtleText),
              ),
              const SizedBox(height: 10),

              // Bottom row: quantity + price + actions
              Row(
                children: [
                  // Quantity chip
                  _infoChip(
                    Icons.inventory_2_outlined,
                    '${item.quantity} pcs',
                    stockColor,
                  ),
                  const SizedBox(width: 8),
                  // Price chip
                  _infoChip(
                    Icons.attach_money_rounded,
                    '₺${item.price.toStringAsFixed(2)}',
                    AppTheme.primary,
                  ),
                  const Spacer(),
                  if (onEdit != null)
                    _iconBtn(
                        Icons.edit_rounded, AppTheme.secondary, onEdit!),
                  if (onDelete != null)
                    _iconBtn(
                        Icons.delete_outline_rounded, AppTheme.error, onDelete!),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Added: ${AppDateUtils.formatShort(item.createdAt)}',
                style: const TextStyle(
                    fontSize: 10, color: AppTheme.subtleText),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _iconBtn(IconData icon, Color color, VoidCallback cb) {
    return InkWell(
      onTap: cb,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }

  Widget _infoChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w600, color: color),
          ),
        ],
      ),
    );
  }
}
