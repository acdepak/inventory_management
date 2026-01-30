import 'package:intl/intl.dart';

class ItemModel {
  final int? id;
  final String name;
  final String? description;
  final double price;
  final int stock;
  final DateTime? createdAt;

  ItemModel({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    required this.stock,
    this.createdAt,
  });

  factory ItemModel.fromMap(Map<String, dynamic> map) {
    return ItemModel(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      price: map['price']?.toDouble() ?? 0.0,
      stock: map['stock'] ?? 0,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'stock': stock,
    };
  }

  String get formattedCreatedAt {
    if (createdAt == null) return '';
    return DateFormat('yyyy-MM-dd HH:mm').format(createdAt!);
  }
}
