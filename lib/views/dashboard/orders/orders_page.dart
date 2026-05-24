import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:aquagas_dispatch/bloc/order/order_bloc.dart';
import 'package:aquagas_dispatch/bloc/dispatcher/dispatcher_bloc.dart';
import 'package:aquagas_dispatch/core/theme/app_theme.dart';
import 'package:aquagas_dispatch/data/models/order_model.dart';
import 'package:aquagas_dispatch/data/models/dispatcher_model.dart';
import 'package:intl/intl.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  @override
  void initState() {
    super.initState();
    // Load orders when page opens
    context.read<OrderBloc>().add(const OrdersLoadRequested());
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Filter Tabs
          const _OrderFilterTabs(),
          const SizedBox(height: 24),

          // Orders Table
          const _OrdersTable(),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────
// FILTER TABS
// ─────────────────────────────────────────
class _OrderFilterTabs extends StatelessWidget {
  const _OrderFilterTabs();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OrderBloc, OrderState>(
      builder: (context, state) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _FilterTab(
                label: 'All Orders',
                count: state.totalOrders,
                isActive: state.selectedFilter == null,
                onTap: () {
                  context
                      .read<OrderBloc>()
                      .add(const OrdersFilterChanged(status: null));
                },
              ),
              const SizedBox(width: 8),
              _FilterTab(
                label: 'Pending',
                count: state.pendingCount,
                isActive: state.selectedFilter == OrderStatus.pending,
                color: AppColors.pending,
                onTap: () {
                  context.read<OrderBloc>().add(
                        const OrdersFilterChanged(status: OrderStatus.pending),
                      );
                },
              ),
              const SizedBox(width: 8),
              _FilterTab(
                label: 'On the Way',
                count: state.onTheWayCount,
                isActive: state.selectedFilter == OrderStatus.onTheWay,
                color: AppColors.onTheWay,
                onTap: () {
                  context.read<OrderBloc>().add(
                        const OrdersFilterChanged(
                            status: OrderStatus.onTheWay),
                      );
                },
              ),
              const SizedBox(width: 8),
              _FilterTab(
                label: 'Delivered',
                count: state.deliveredCount,
                isActive: state.selectedFilter == OrderStatus.delivered,
                color: AppColors.delivered,
                onTap: () {
                  context.read<OrderBloc>().add(
                        const OrdersFilterChanged(
                            status: OrderStatus.delivered),
                      );
                },
              ),
              const SizedBox(width: 8),
              _FilterTab(
                label: 'Cancelled',
                count: state.cancelledCount,
                isActive: state.selectedFilter == OrderStatus.cancelled,
                color: AppColors.cancelled,
                onTap: () {
                  context.read<OrderBloc>().add(
                        const OrdersFilterChanged(
                            status: OrderStatus.cancelled),
                      );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterTab extends StatelessWidget {
  final String label;
  final int count;
  final bool isActive;
  final Color? color;
  final VoidCallback onTap;

  const _FilterTab({
    required this.label,
    required this.count,
    required this.isActive,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: isActive
                ? (color ?? AppColors.primary).withOpacity(0.12)
                : AppColors.background,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isActive
                  ? (color ?? AppColors.primary).withOpacity(0.4)
                  : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                  color: isActive
                      ? (color ?? AppColors.primary)
                      : AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: isActive
                      ? (color ?? AppColors.primary)
                      : AppColors.border,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  count.toString(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isActive ? Colors.white : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// ORDERS TABLE
// ─────────────────────────────────────────
class _OrdersTable extends StatelessWidget {
  const _OrdersTable();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OrderBloc, OrderState>(
      builder: (context, state) {
        return BlocListener<OrderBloc, OrderState>(
          listener: (context, orderState) {
            if (orderState.successMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(orderState.successMessage!),
                  backgroundColor: AppColors.delivered,
                ),
              );
              Future.delayed(const Duration(seconds: 2), () {
                context.read<OrderBloc>().add(const OrderMessagesCleared());
              });
            }
            if (orderState.errorMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(orderState.errorMessage!),
                  backgroundColor: AppColors.cancelled,
                ),
              );
            }
          },
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Table Header
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: AppColors.border),
                    ),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 60,
                        child: Text(
                          'Order ID',
                          style: _headerStyle(),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          'Customer',
                          style: _headerStyle(),
                        ),
                      ),
                      SizedBox(
                        width: 120,
                        child: Text(
                          'Items',
                          style: _headerStyle(),
                        ),
                      ),
                      SizedBox(
                        width: 80,
                        child: Text(
                          'Product',
                          style: _headerStyle(),
                        ),
                      ),
                      SizedBox(
                        width: 100,
                        child: Text(
                          'Status',
                          style: _headerStyle(),
                        ),
                      ),
                      SizedBox(
                        width: 120,
                        child: Text(
                          'Dispatcher',
                          style: _headerStyle(),
                        ),
                      ),
                      SizedBox(
                        width: 80,
                        child: Text(
                          'Amount',
                          style: _headerStyle(),
                        ),
                      ),
                      SizedBox(
                        width: 80,
                        child: Text(
                          'Time',
                          style: _headerStyle(),
                        ),
                      ),
                      SizedBox(
                        width: 100,
                        child: Text(
                          'Actions',
                          style: _headerStyle(),
                        ),
                      ),
                    ],
                  ),
                ),

                // Table Rows
                if (state.filteredOrders.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Text(
                        'No orders found',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: state.filteredOrders.length,
                    separatorBuilder: (_, __) => Divider(
                      color: AppColors.border,
                      height: 1,
                    ),
                    itemBuilder: (context, index) {
                      final order = state.filteredOrders[index];
                      return _OrderTableRow(order: order);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  TextStyle _headerStyle() {
    return const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    );
  }
}

// ─────────────────────────────────────────
// ORDER TABLE ROW
// ─────────────────────────────────────────
class _OrderTableRow extends StatelessWidget {
  final OrderModel order;

  const _OrderTableRow({required this.order});

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return AppColors.pending;
      case OrderStatus.onTheWay:
        return AppColors.onTheWay;
      case OrderStatus.delivered:
        return AppColors.delivered;
      case OrderStatus.cancelled:
        return AppColors.cancelled;
    }
  }

  String _formatTime(DateTime time) {
    return DateFormat('MMM dd, hh:mm a').format(time);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          // Order ID
          SizedBox(
            width: 60,
            child: Text(
              order.id.substring(0, 8).toUpperCase(),
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // Customer
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.customer,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  order.customerPhone,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          // Items
          SizedBox(
            width: 120,
            child: _ItemsDisplay(items: order.items),
          ),

          // Product
          SizedBox(
            width: 80,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: order.product == ProductType.lpg
                    ? Colors.orange.withOpacity(0.12)
                    : Colors.blue.withOpacity(0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                order.product.label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: order.product == ProductType.lpg
                      ? Colors.orange[700]
                      : Colors.blue[700],
                ),
              ),
            ),
          ),

          // Status
          SizedBox(
            width: 100,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _getStatusColor(order.status).withOpacity(0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                order.status.label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: _getStatusColor(order.status),
                ),
              ),
            ),
          ),

          // Dispatcher
          SizedBox(
            width: 120,
            child: Text(
              order.dispatcherName ?? '-',
              style: TextStyle(
                fontSize: 12,
                color: order.dispatcherName != null
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // Amount
          SizedBox(
            width: 80,
            child: Text(
              '₱${order.amount.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),

          // Time
          SizedBox(
            width: 80,
            child: Text(
              _formatTime(order.time),
              style: TextStyle(
                fontSize: 10,
                color: AppColors.textSecondary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // Actions
          SizedBox(
            width: 100,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Assign Dispatcher Button
                if (order.dispatcherId == null &&
                    order.status == OrderStatus.pending)
                  Tooltip(
                    message: 'Assign Dispatcher',
                    child: IconButton(
                      icon: const Icon(
                        Icons.person_add_rounded,
                        size: 16,
                        color: AppColors.primary,
                      ),
                      onPressed: () {
                        _showAssignDispatcherDialog(context, order);
                      },
                    ),
                  )
                else
                  const SizedBox(width: 40),

                // Delete Button
                Tooltip(
                  message: 'Delete Order',
                  child: IconButton(
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      size: 16,
                      color: AppColors.cancelled,
                    ),
                    onPressed: () {
                      _showDeleteDialog(context, order);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAssignDispatcherDialog(BuildContext context, OrderModel order) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return BlocBuilder<DispatcherBloc, DispatcherState>(
          builder: (context, dispatcherState) {
            final activeDispatchers = dispatcherState.activeDispatchers;

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Text('Assign Dispatcher'),
              content: activeDispatchers.isEmpty
                  ? const Text('No active dispatchers available')
                  : SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(
                          activeDispatchers.length,
                          (index) {
                            final dispatcher = activeDispatchers[index];
                            return _DispatcherOption(
                              dispatcher: dispatcher,
                              onTap: () {
                                context.read<OrderBloc>().add(
                                      OrderDispatcherAssigned(
                                        orderId: order.id,
                                        dispatcherId: dispatcher.id,
                                        dispatcherName: dispatcher.name,
                                      ),
                                    );
                                Navigator.pop(dialogContext);
                              },
                            );
                          },
                        ),
                      ),
                    ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showDeleteDialog(BuildContext context, OrderModel order) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Delete Order'),
        content: Text(
          'Are you sure you want to delete order ${order.id.substring(0, 8)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.cancelled,
            ),
            onPressed: () {
              context.read<OrderBloc>().add(
                    OrderDeleteRequested(orderId: order.id),
                  );
              Navigator.pop(dialogContext);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────
// DISPATCHER OPTION
// ─────────────────────────────────────────
class _DispatcherOption extends StatelessWidget {
  final DispatcherModel dispatcher;
  final VoidCallback onTap;

  const _DispatcherOption({
    required this.dispatcher,
    required this.onTap,
  });

  Color _getStatusColor(DispatcherStatus status) {
    switch (status) {
      case DispatcherStatus.online:
        return AppColors.online;
      case DispatcherStatus.onDelivery:
        return AppColors.onDelivery;
      case DispatcherStatus.offline:
        return AppColors.offline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: _getStatusColor(dispatcher.status)
                    .withOpacity(0.2),
                child: Icon(
                  Icons.delivery_dining_rounded,
                  size: 14,
                  color: _getStatusColor(dispatcher.status),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dispatcher.name,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      dispatcher.vehicle,
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getStatusColor(dispatcher.status).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  dispatcher.status.label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: _getStatusColor(dispatcher.status),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// ITEMS DISPLAY
// ─────────────────────────────────────────
class _ItemsDisplay extends StatefulWidget {
  final List<OrderItem> items;

  const _ItemsDisplay({required this.items});

  @override
  State<_ItemsDisplay> createState() => _ItemsDisplayState();
}

class _ItemsDisplayState extends State<_ItemsDisplay> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return Text(
        'No items',
        style: TextStyle(
          fontSize: 12,
          color: AppColors.textSecondary,
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        setState(() {
          _expanded = !_expanded;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.12),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: Colors.green.withOpacity(0.3),
          ),
        ),
        child: _expanded
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${widget.items.length} item${widget.items.length > 1 ? 's' : ''}',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 4),
                  ...widget.items.map((item) => Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Text(
                          '• ${item.quantity} ${item.unit} - ${item.name}',
                          style: TextStyle(
                            fontSize: 9,
                            color: Colors.green[700],
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      )),
                ],
              )
            : Text(
                '${widget.items.length} item${widget.items.length > 1 ? 's' : ''}',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Colors.green,
                ),
              ),
      ),
    );
  }
}