import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

// Item in an order
class OrderItem extends Equatable {
  final String id;
  final String name;
  final double quantity;
  final String unit;
  final double price;
  final bool delivered;

  const OrderItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.price,
    this.delivered = false,
  });

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      quantity: (map['quantity'] ?? 0).toDouble(),
      unit: map['unit'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      delivered: map['delivered'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'quantity': quantity,
      'unit': unit,
      'price': price,
      'delivered': delivered,
    };
  }

  OrderItem copyWith({
    String? id,
    String? name,
    double? quantity,
    String? unit,
    double? price,
    bool? delivered,
  }) {
    return OrderItem(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      price: price ?? this.price,
      delivered: delivered ?? this.delivered,
    );
  }

  @override
  List<Object?> get props => [id, name, quantity, unit, price, delivered];
}

enum OrderStatus {
  pending,
  onTheWay,
  delivered,
  cancelled,
}

extension OrderStatusExtension on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.onTheWay:
        return 'On the Way';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  String get value {
    switch (this) {
      case OrderStatus.pending:
        return 'pending';
      case OrderStatus.onTheWay:
        return 'on_the_way';
      case OrderStatus.delivered:
        return 'delivered';
      case OrderStatus.cancelled:
        return 'cancelled';
    }
  }

  static OrderStatus fromString(String value) {
    switch (value) {
      case 'on_the_way':
        return OrderStatus.onTheWay;
      case 'delivered':
        return OrderStatus.delivered;
      case 'cancelled':
        return OrderStatus.cancelled;
      default:
        return OrderStatus.pending;
    }
  }
}

enum ProductType {
  lpg,
  water,
}

extension ProductTypeExtension on ProductType {
  String get label {
    switch (this) {
      case ProductType.lpg:
        return 'LPG';
      case ProductType.water:
        return 'Water';
    }
  }

  String get value {
    switch (this) {
      case ProductType.lpg:
        return 'lpg';
      case ProductType.water:
        return 'water';
    }
  }

  static ProductType fromString(String value) {
    switch (value) {
      case 'water':
        return ProductType.water;
      default:
        return ProductType.lpg;
    }
  }
}

class OrderModel extends Equatable {
  final String id;
  final String customer;
  final String customerAddress;
  final String customerPhone;
  final ProductType product;
  final OrderStatus status;
  final DateTime time;
  final double amount;
  final String? dispatcherId;
  final String? dispatcherName;
  final List<OrderItem> items;
  final String? tripId;

  const OrderModel({
    required this.id,
    required this.customer,
    required this.customerAddress,
    required this.customerPhone,
    required this.product,
    required this.status,
    required this.time,
    required this.amount,
    this.dispatcherId,
    this.dispatcherName,
    this.items = const [],
    this.tripId,
  });

  factory OrderModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final itemsList = (data['items'] as List<dynamic>?)
            ?.map((item) => OrderItem.fromMap(item as Map<String, dynamic>))
            .toList() ??
        [];
    return OrderModel(
      id: doc.id,
      customer: data['customer'] ?? '',
      customerAddress: data['customerAddress'] ?? '',
      customerPhone: data['customerPhone'] ?? '',
      product: ProductTypeExtension.fromString(data['product'] ?? 'lpg'),
      status: OrderStatusExtension.fromString(data['status'] ?? 'pending'),
      time: (data['time'] as Timestamp).toDate(),
      amount: (data['amount'] ?? 0).toDouble(),
      dispatcherId: data['dispatcherId'],
      dispatcherName: data['dispatcherName'],
      items: itemsList,
      tripId: data['tripId'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'customer': customer,
      'customerAddress': customerAddress,
      'customerPhone': customerPhone,
      'product': product.value,
      'status': status.value,
      'time': Timestamp.fromDate(time),
      'amount': amount,
      'dispatcherId': dispatcherId,
      'dispatcherName': dispatcherName,
      'items': items.map((item) => item.toMap()).toList(),
      'tripId': tripId,
    };
  }

  OrderModel copyWith({
    String? id,
    String? customer,
    String? customerAddress,
    String? customerPhone,
    ProductType? product,
    OrderStatus? status,
    DateTime? time,
    double? amount,
    String? dispatcherId,
    String? dispatcherName,
    List<OrderItem>? items,
    String? tripId,
  }) {
    return OrderModel(
      id: id ?? this.id,
      customer: customer ?? this.customer,
      customerAddress: customerAddress ?? this.customerAddress,
      customerPhone: customerPhone ?? this.customerPhone,
      product: product ?? this.product,
      status: status ?? this.status,
      time: time ?? this.time,
      amount: amount ?? this.amount,
      dispatcherId: dispatcherId ?? this.dispatcherId,
      dispatcherName: dispatcherName ?? this.dispatcherName,
      items: items ?? this.items,
      tripId: tripId ?? this.tripId,
    );
  }

  @override
  List<Object?> get props => [
        id,
        customer,
        customerAddress,
        customerPhone,
        product,
        status,
        time,
        amount,
        dispatcherId,
        dispatcherName,
        items,
        tripId,
      ];
}