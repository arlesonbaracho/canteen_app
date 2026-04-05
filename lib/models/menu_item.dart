import 'package:cloud_firestore/cloud_firestore.dart';

class MenuItemModel {
  final String id;
  final String name;
  final double price;
  final bool available;

  MenuItemModel({required this.id, required this.name, required this.price, this.available = true});

  factory MenuItemModel.fromMap(String id, Map<String, dynamic> m) => MenuItemModel(
    id: id,
    name: m['name'] ?? '',
    price: (m['price'] ?? 0).toDouble(),
    available: m['available'] ?? true,
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'price': price,
    'available': available,
    'createdAt': FieldValue.serverTimestamp(),
  };
}
