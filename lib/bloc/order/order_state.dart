part of 'order_bloc.dart';

enum OrderStateStatus {
  initial,
  loading,
  loaded,
  error,
  success,
}

class OrderState extends Equatable {
  final OrderStateStatus status;
  final List<OrderModel> orders;
  final OrderStatus? selectedFilter;
  final String? errorMessage;
  final String? successMessage;

  const OrderState({
    this.status = OrderStateStatus.initial,
    this.orders = const [],
    this.selectedFilter,
    this.errorMessage,
    this.successMessage,
  });

  factory OrderState.initial() => const OrderState(
        status: OrderStateStatus.initial,
      );

  factory OrderState.loading() => const OrderState(
        status: OrderStateStatus.loading,
      );

  // Filtered orders getter
  List<OrderModel> get filteredOrders {
    if (selectedFilter == null) return orders;
    return orders.where((o) => o.status == selectedFilter).toList();
  }

  // Summary getters
  int get totalOrders => orders.length;

  int get pendingCount =>
      orders.where((o) => o.status == OrderStatus.pending).length;

  int get onTheWayCount =>
      orders.where((o) => o.status == OrderStatus.onTheWay).length;

  int get deliveredCount =>
      orders.where((o) => o.status == OrderStatus.delivered).length;

  int get cancelledCount =>
      orders.where((o) => o.status == OrderStatus.cancelled).length;

  // Today's orders
  List<OrderModel> get todayOrders {
    final now = DateTime.now();
    return orders.where((o) =>
        o.time.year == now.year &&
        o.time.month == now.month &&
        o.time.day == now.day).toList();
  }

  // Today's revenue
  double get todayRevenue {
    return todayOrders
        .where((o) => o.status == OrderStatus.delivered)
        .fold(0, (sum, o) => sum + o.amount);
  }

  OrderState copyWith({
    OrderStateStatus? status,
    List<OrderModel>? orders,
    OrderStatus? selectedFilter,
    bool clearFilter = false,
    String? errorMessage,
    String? successMessage,
  }) {
    return OrderState(
      status: status ?? this.status,
      orders: orders ?? this.orders,
      selectedFilter: clearFilter ? null : selectedFilter ?? this.selectedFilter,
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        orders,
        selectedFilter,
        errorMessage,
        successMessage,
      ];
}