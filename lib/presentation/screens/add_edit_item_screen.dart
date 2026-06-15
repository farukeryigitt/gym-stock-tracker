// lib/presentation/screens/add_edit_item_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/models/stock_item.dart';
import '../state/stock_provider.dart';
import '../../theme/app_theme.dart';

class AddEditItemScreen extends StatefulWidget {
  final StockItem? item;
  const AddEditItemScreen({super.key, this.item});

  @override
  State<AddEditItemScreen> createState() => _AddEditItemScreenState();
}

class _AddEditItemScreenState extends State<AddEditItemScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameCtrl;
  late TextEditingController _skuCtrl;
  late TextEditingController _priceCtrl;
  late TextEditingController _qtyCtrl;
  late TextEditingController _thresholdCtrl;
  late TextEditingController _descCtrl;
  late String _category;

  bool get _isEdit => widget.item != null;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.item?.name ?? '');
    _skuCtrl = TextEditingController(text: widget.item?.sku ?? '');
    _priceCtrl = TextEditingController(
        text: widget.item != null
            ? widget.item!.price.toStringAsFixed(2)
            : '');
    _qtyCtrl = TextEditingController(
        text: widget.item != null ? '${widget.item!.quantity}' : '');
    _thresholdCtrl = TextEditingController(
        text: widget.item != null
            ? '${widget.item!.lowStockThreshold}'
            : '5');
    _descCtrl =
        TextEditingController(text: widget.item?.description ?? '');
    _category =
        widget.item?.category ?? AppConstants.categories.first;
  }

  @override
  void dispose() {
    for (final c in [
      _nameCtrl,
      _skuCtrl,
      _priceCtrl,
      _qtyCtrl,
      _thresholdCtrl,
      _descCtrl
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<StockProvider>();
    bool success;

    if (_isEdit) {
      final updated = widget.item!.copyWith(
        name: _nameCtrl.text.trim(),
        sku: _skuCtrl.text.trim().toUpperCase(),
        category: _category,
        price: double.parse(_priceCtrl.text),
        quantity: int.parse(_qtyCtrl.text),
        lowStockThreshold: int.parse(_thresholdCtrl.text),
        description: _descCtrl.text.trim(),
        updatedAt: DateTime.now(),
      );
      success = await provider.editItem(updated);
    } else {
      final newItem = StockItem(
        name: _nameCtrl.text.trim(),
        sku: _skuCtrl.text.trim().toUpperCase(),
        category: _category,
        price: double.parse(_priceCtrl.text),
        quantity: int.parse(_qtyCtrl.text),
        lowStockThreshold: int.parse(_thresholdCtrl.text),
        description: _descCtrl.text.trim(),
        createdAt: DateTime.now(),
      );
      success = await provider.addItem(newItem);
    }

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(_isEdit ? 'Item updated!' : 'Item added!'),
          backgroundColor: AppTheme.accent,
        ));
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(provider.errorMessage ?? 'An error occurred'),
          backgroundColor: AppTheme.error,
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final catColor = AppTheme.categoryColor(_category);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Item' : 'Add New Item'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      catColor.withValues(alpha: 0.12),
                      catColor.withValues(alpha: 0.02)
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: catColor.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    Icon(
                      _isEdit
                          ? Icons.edit_rounded
                          : Icons.add_box_rounded,
                      color: catColor,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      _isEdit
                          ? 'Update item details'
                          : 'Create a new stock item',
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              _label('Item Name'),
              TextFormField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  hintText: 'e.g., Wireless Headphones',
                  prefixIcon: Icon(Icons.label_rounded),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Item name is required'
                    : null,
              ),
              const SizedBox(height: 16),

              _label('SKU (Stock Keeping Unit)'),
              TextFormField(
                controller: _skuCtrl,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  hintText: 'e.g., ELEC-001',
                  prefixIcon: Icon(Icons.qr_code_rounded),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'SKU is required'
                    : null,
              ),
              const SizedBox(height: 16),

              _label('Category'),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.category_rounded),
                ),
                items: AppConstants.categories
                    .map((c) =>
                        DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _category = v);
                },
              ),
              const SizedBox(height: 16),

              // Price + Quantity row
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label('Price (\$)'),
                        TextFormField(
                          controller: _priceCtrl,
                          keyboardType:
                              const TextInputType.numberWithOptions(
                                  decimal: true),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                                RegExp(r'^\d+\.?\d{0,2}')),
                          ],
                          decoration: const InputDecoration(
                            hintText: '0.00',
                            prefixIcon: Icon(Icons.attach_money_rounded),
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'Price is required';
                            }
                            if (double.tryParse(v) == null) {
                              return 'Enter a valid price';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label('Quantity (pcs)'),
                        TextFormField(
                          controller: _qtyCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          decoration: const InputDecoration(
                            hintText: '0',
                            prefixIcon: Icon(Icons.inventory_2_rounded),
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'Quantity is required';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              _label('Low Stock Threshold'),
              TextFormField(
                controller: _thresholdCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly
                ],
                decoration: const InputDecoration(
                  hintText: '5',
                  prefixIcon: Icon(Icons.warning_amber_rounded),
                  helperText:
                      'Alerts when quantity drops below this',
                ),
                validator: (v) => (v == null || v.isEmpty)
                    ? 'Threshold is required'
                    : null,
              ),
              const SizedBox(height: 16),

              _label('Description'),
              TextFormField(
                controller: _descCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText:
                      'Add notes about the item...',
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(bottom: 64),
                    child: Icon(Icons.description_rounded),
                  ),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Description is required'
                    : null,
              ),
              const SizedBox(height: 32),

              ElevatedButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.save_rounded),
                label:
                    Text(_isEdit ? 'Update' : 'Save Item'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 54),
                  backgroundColor: catColor,
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text,
            style: const TextStyle(
                fontWeight: FontWeight.w600, fontSize: 13)),
      );
}
