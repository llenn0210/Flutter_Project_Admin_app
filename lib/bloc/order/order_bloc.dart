import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:aquagas_dispatch/data/models/order_model.dart';
import 'package:aquagas_dispatch/data/services/order_service.dart';

part 'order_event.dart';
part 'order_state.dart';

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final OrderService _orderService;
  StreamSubscription<List<OrderModel>>? _ordersSubscription;

  OrderBloc({required OrderService orderService})
      : _orderService = orderService,
        super(OrderState.initial()) {
    on<OrdersLoadRequested>(_onOrdersLoadRequested);
    on<OrdersFilterChanged>(_onOrdersFilterChanged);
    on<OrderAddRequested>(_onOrderAddRequested);
    on<OrderStatusUpdateRequested>(_onOrderStatusUpdateRequested);
    on<OrderDeleteRequested>(_onOrderDeleteRequested);
    on<OrderDispatcherAssigned>(_onOrderDispatcherAssigned);
    on<OrderMessagesCleared>(_onOrderMessagesCleared);
  }

  // Load orders with real-time stream
  Future<void> _onOrdersLoadRequested(
    OrdersLoadRequested event,
    Emitter<OrderState> emit,
  ) async {
    emit(OrderState.loading());
    await emit.forEach<List<OrderModel>>(
      _orderService.getOrdersStream(),
      onData: (orders) => state.copyWith(
        status: OrderStateStatus.loaded,
        orders: orders,
      ),
      onError: (error, _) => state.copyWith(
        status: OrderStateStatus.error,
        errorMessage: 'Failed to load orders: $error',
      ),
    );
  }

  // Filter orders
  void _onOrdersFilterChanged(
    OrdersFilterChanged event,
    Emitter<OrderState> emit,
  ) {
    if (event.status == null) {
      emit(state.copyWith(clearFilter: true));
    } else {
      emit(state.copyWith(selectedFilter: event.status));
    }
  }

  // Add order
  Future<void> _onOrderAddRequested(
    OrderAddRequested event,
    Emitter<OrderState> emit,
  ) async {
    try {
      await _orderService.addOrder(event.order);
      emit(state.copyWith(
        status: OrderStateStatus.success,
        successMessage: 'Order added successfully!',
      ));
    } catch (e) {
      emit(state.copyWith(
        status: OrderStateStatus.error,
        errorMessage: 'Failed to add order: $e',
      ));
    }
  }

  // Update order status
  Future<void> _onOrderStatusUpdateRequested(
    OrderStatusUpdateRequested event,
    Emitter<OrderState> emit,
  ) async {
    try {
      await _orderService.updateOrderStatus(
        orderId: event.orderId,
        status: event.status,
      );
      emit(state.copyWith(
        status: OrderStateStatus.success,
        successMessage: 'Order status updated!',
      ));
    } catch (e) {
      emit(state.copyWith(
        status: OrderStateStatus.error,
        errorMessage: 'Failed to update order: $e',
      ));
    }
  }

  // Delete order
  Future<void> _onOrderDeleteRequested(
    OrderDeleteRequested event,
    Emitter<OrderState> emit,
  ) async {
    try {
      await _orderService.deleteOrder(event.orderId);
      emit(state.copyWith(
        status: OrderStateStatus.success,
        successMessage: 'Order deleted successfully!',
      ));
    } catch (e) {
      emit(state.copyWith(
        status: OrderStateStatus.error,
        errorMessage: 'Failed to delete order: $e',
      ));
    }
  }

  // Assign dispatcher
  Future<void> _onOrderDispatcherAssigned(
    OrderDispatcherAssigned event,
    Emitter<OrderState> emit,
  ) async {
    try {
      await _orderService.assignDispatcher(
        orderId: event.orderId,
        dispatcherId: event.dispatcherId,
        dispatcherName: event.dispatcherName,
      );
      emit(state.copyWith(
        status: OrderStateStatus.success,
        successMessage: 'Dispatcher assigned successfully!',
      ));
    } catch (e) {
      emit(state.copyWith(
        status: OrderStateStatus.error,
        errorMessage: 'Failed to assign dispatcher: $e',
      ));
    }
  }

  // Clear messages
  void _onOrderMessagesCleared(
    OrderMessagesCleared event,
    Emitter<OrderState> emit,
  ) {
    emit(state.copyWith(
      status: OrderStateStatus.loaded,
      errorMessage: null,
      successMessage: null,
    ));
  }

  @override
  Future<void> close() {
    _ordersSubscription?.cancel();
    return super.close();
  }
}