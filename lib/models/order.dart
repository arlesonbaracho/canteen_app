import 'package:cloud_firestore/cloud_firestore.dart';

class OrderItem {
  final String menuId;
  final String name;
  final int qty;
  final double price;

  OrderItem({required this.menuId, required this.name, required this.qty, required this.price});

  Map<String, dynamic> toMap() => {
    'menuId': menuId,
    'name': name,
    'qty': qty,
    'price': price,
  };

  factory OrderItem.fromMap(Map<String, dynamic> m) => OrderItem(
    menuId: m['menuId'] ?? '',
    name: m['name'] ?? '',
    qty: (m['qty'] ?? 0),
    price: (m['price'] ?? 0).toDouble(),
  );
}

class OrderModel {
  final String id;
  final String vendorId;
  final List<OrderItem> items;
  final double total;
  final String status;
  final DateTime createdAt;

  OrderModel({required this.id, required this.vendorId, required this.items, required this.total, required this.status, required this.createdAt});

  factory OrderModel.fromDoc(String id, Map<String, dynamic> m) => OrderModel(
    id: id,
    vendorId: m['vendorId'] ?? '',
    items: (m['items'] as List<dynamic>?)?.map((it) => OrderItem.fromMap(Map<String, dynamic>.from(it))).toList() ?? [],
    total: (m['total'] ?? 0).toDouble(),
    status: m['status'] ?? 'placed',
    createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
  );
}
