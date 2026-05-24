part of 'order_bloc.dart';

abstract class OrderEvent extends Equatable {
  const OrderEvent();

  @override
  List<Object?> get props => [];
}

// Load all orders
class OrdersLoadRequested extends OrderEvent {
  const OrdersLoadRequested();
}

// Filter orders by status
class OrdersFilterChanged extends OrderEvent {
  final OrderStatus? status;

  const OrdersFilterChanged({this.status});

  @override
  List<Object?> get props => [status];
}

// Add new order
class OrderAddRequested extends OrderEvent {
  final OrderModel order;

  const OrderAddRequested({required this.order});

  @override
  List<Object?> get props => [order];
}

// Update order status
class OrderStatusUpdateRequested extends OrderEvent {
  final String orderId;
  final OrderStatus status;

  const OrderStatusUpdateRequested({
    required this.orderId,
    required this.status,
  });

  @override
  List<Object?> get props => [orderId, status];
}

// Delete order
class OrderDeleteRequested extends OrderEvent {
  final String orderId;

  const OrderDeleteRequested({required this.orderId});

  @override
  List<Object?> get props => [orderId];
}

// Assign dispatcher to order
class OrderDispatcherAssigned extends OrderEvent {
  final String orderId;
  final String dispatcherId;
  final String dispatcherName;

  const OrderDispatcherAssigned({
    required this.orderId,
    required this.dispatcherId,
    required this.dispatcherName,
  });

  @override
  List<Object?> get props => [orderId, dispatcherId, dispatcherName];
}

// Clear messages
class OrderMessagesCleared extends OrderEvent {
  const OrderMessagesCleared();
}