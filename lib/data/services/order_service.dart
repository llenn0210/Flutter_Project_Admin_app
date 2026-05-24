import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:aquagas_dispatch/data/models/order_model.dart';

class OrderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'orders';

  // Get all orders stream (real-time)
  Stream<List<OrderModel>> getOrdersStream() {
    return _firestore
        .collection(_collection)
        .orderBy('time', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromFirestore(doc))
            .toList());
  }

  // Get orders by status stream (real-time)
  Stream<List<OrderModel>> getOrdersByStatusStream(OrderStatus status) {
    return _firestore
        .collection(_collection)
        .where('status', isEqualTo: status.value)
        .orderBy('time', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromFirestore(doc))
            .toList());
  }

  // Get today's orders stream
  Stream<List<OrderModel>> getTodayOrdersStream() {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

    return _firestore
        .collection(_collection)
        .where('time',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('time', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromFirestore(doc))
            .toList());
  }

  // Get this week's orders for chart
  Future<Map<String, int>> getWeeklyOrderCount() async {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final startOfWeek =
        DateTime(weekStart.year, weekStart.month, weekStart.day);

    final snapshot = await _firestore
        .collection(_collection)
        .where('time',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startOfWeek))
        .get();

    final Map<String, int> weeklyCount = {
      'Mon': 0,
      'Tue': 0,
      'Wed': 0,
      'Thu': 0,
      'Fri': 0,
      'Sat': 0,
      'Sun': 0,
    };

    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    for (final doc in snapshot.docs) {
      final order = OrderModel.fromFirestore(doc);
      final dayIndex = order.time.weekday - 1;
      weeklyCount[days[dayIndex]] = (weeklyCount[days[dayIndex]] ?? 0) + 1;
    }

    return weeklyCount;
  }

  // Get today's revenue
  Future<double> getTodayRevenue() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

    final snapshot = await _firestore
        .collection(_collection)
        .where('status', isEqualTo: OrderStatus.delivered.value)
        .where('time',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('time', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
        .get();

    double total = 0;
    for (final doc in snapshot.docs) {
      final order = OrderModel.fromFirestore(doc);
      total += order.amount;
    }
    return total;
  }

  // Add new order
  Future<void> addOrder(OrderModel order) async {
    await _firestore.collection(_collection).add(order.toFirestore());
  }

  // Update order status
  Future<void> updateOrderStatus({
    required String orderId,
    required OrderStatus status,
  }) async {
    await _firestore.collection(_collection).doc(orderId).update({
      'status': status.value,
    });
  }

  // Update order
  Future<void> updateOrder(OrderModel order) async {
    await _firestore
        .collection(_collection)
        .doc(order.id)
        .update(order.toFirestore());
  }

  // Delete order
  Future<void> deleteOrder(String orderId) async {
    await _firestore.collection(_collection).doc(orderId).delete();
  }

  // Assign dispatcher to order
  Future<void> assignDispatcher({
    required String orderId,
    required String dispatcherId,
    required String dispatcherName,
  }) async {
    await _firestore.collection(_collection).doc(orderId).update({
      'dispatcherId': dispatcherId,
      'dispatcherName': dispatcherName,
      'status': OrderStatus.onTheWay.value,
    });
  }

  // Add items to an order
  Future<void> addItemsToOrder({
    required String orderId,
    required List<OrderItem> items,
  }) async {
    final currentOrder = await _firestore.collection(_collection).doc(orderId).get();
    final existingItems = (currentOrder['items'] as List<dynamic>?)?.map((item) => OrderItem.fromMap(item as Map<String, dynamic>)).toList() ?? [];
    
    final updatedItems = [...existingItems, ...items];
    await _firestore.collection(_collection).doc(orderId).update({
      'items': updatedItems.map((item) => item.toMap()).toList(),
    });
  }

  // Update an item in an order
  Future<void> updateItemInOrder({
    required String orderId,
    required String itemId,
    required OrderItem updatedItem,
  }) async {
    final currentOrder = await _firestore.collection(_collection).doc(orderId).get();
    final items = (currentOrder['items'] as List<dynamic>?)?.map((item) => OrderItem.fromMap(item as Map<String, dynamic>)).toList() ?? [];
    
    final updatedItems = items.map((item) => item.id == itemId ? updatedItem : item).toList();
    await _firestore.collection(_collection).doc(orderId).update({
      'items': updatedItems.map((item) => item.toMap()).toList(),
    });
  }

  // Remove an item from an order
  Future<void> removeItemFromOrder({
    required String orderId,
    required String itemId,
  }) async {
    final currentOrder = await _firestore.collection(_collection).doc(orderId).get();
    final items = (currentOrder['items'] as List<dynamic>?)?.map((item) => OrderItem.fromMap(item as Map<String, dynamic>)).toList() ?? [];
    
    final updatedItems = items.where((item) => item.id != itemId).toList();
    await _firestore.collection(_collection).doc(orderId).update({
      'items': updatedItems.map((item) => item.toMap()).toList(),
    });
  }

  // Get orders by trip ID
  Stream<List<OrderModel>> getOrdersByTripId(String tripId) {
    return _firestore
        .collection(_collection)
        .where('tripId', isEqualTo: tripId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromFirestore(doc))
            .toList());
  }

  // Assign order to trip
  Future<void> assignOrderToTrip({
    required String orderId,
    required String tripId,
  }) async {
    await _firestore.collection(_collection).doc(orderId).update({
      'tripId': tripId,
    });
  }
}