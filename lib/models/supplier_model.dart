import 'package:intl/intl.dart';

class SupplierModel {
  int? id;
  final String name;
  final String? email;
  final String? phone;
  final String? address;
  final DateTime? createdAt;

  SupplierModel({
    this.id,
    required this.name,
    this.email,
    this.phone,
    this.address,
    this.createdAt,
  });

  factory SupplierModel.fromMap(Map<String, dynamic> map) {
    return SupplierModel(
      id: map['id'],
      name: map['name'],
      email: map['email'],
      phone: map['phone'],
      address: map['address'],
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
    };
  }

  String get formattedCreatedAt {
    if (createdAt == null) return '';
    return DateFormat('yyyy-MM-dd HH:mm').format(createdAt!);
  }
}
