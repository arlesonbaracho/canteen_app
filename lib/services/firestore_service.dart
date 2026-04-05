import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<OrderModel>> ordersStreamForOperator() {
    return _db.collection('orders').orderBy('createdAt', descending: true).snapshots().map((snap) =>
      snap.docs.map((d) => OrderModel.fromDoc(d.id, d.data())).toList()
    );
  }

  Stream<List<QueryDocumentSnapshot>> menuStream() {
    return _db.collection('menu').orderBy('createdAt', descending: true).snapshots().map((snap) => snap.docs);
  }

  Future<String> createOrder(Map<String, dynamic> orderData) async {
    final ref = await _db.collection('orders').add(orderData);
    return ref.id;
  }

  Future<void> updateOrderStatus(String orderId, String status) async {
    await _db.collection('orders').doc(orderId).update({'status': status});
  }

  Future<void> addMenuItem(Map<String, dynamic> menuData) async {
    await _db.collection('menu').add(menuData);
  }

  Future<void> updateMenu(String id, Map<String, dynamic> data) async {
    await _db.collection('menu').doc(id).update(data);
  }

  Future<void> deleteMenu(String id) async {
    await _db.collection('menu').doc(id).delete();
  }
}
