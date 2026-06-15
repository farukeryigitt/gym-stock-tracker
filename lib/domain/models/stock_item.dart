// lib/domain/models/stock_item.dart

class StockItem {
  final int? id;
  final String name;
  final String sku;
  final String category;
  final double price;
  final int quantity;
  final int lowStockThreshold;
  final String description;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const StockItem({
    this.id,
    required this.name,
    required this.sku,
    required this.category,
    required this.price,
    required this.quantity,
    required this.lowStockThreshold,
    required this.description,
    required this.createdAt,
    this.updatedAt,
  });

  bool get isLowStock => quantity <= lowStockThreshold;
  bool get isOutOfStock => quantity <= 0;

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'sku': sku,
      'category': category,
      'price': price,
      'quantity': quantity,
      'low_stock_threshold': lowStockThreshold,
      'description': description,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  factory StockItem.fromMap(Map<String, dynamic> map) {
    return StockItem(
      id: map['id'] as int?,
      name: map['name'] as String,
      sku: map['sku'] as String,
      category: map['category'] as String,
      price: (map['price'] as num).toDouble(),
      quantity: map['quantity'] as int,
      lowStockThreshold: map['low_stock_threshold'] as int,
      description: map['description'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : null,
    );
  }

  StockItem copyWith({
    int? id,
    String? name,
    String? sku,
    String? category,
    double? price,
    int? quantity,
    int? lowStockThreshold,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return StockItem(
      id: id ?? this.id,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      category: category ?? this.category,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'StockItem(id: $id, name: $name, sku: $sku, quantity: $quantity, price: $price)';
  }
}
