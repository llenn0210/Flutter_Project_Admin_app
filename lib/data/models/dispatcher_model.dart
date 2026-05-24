import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

// Trip class to track a dispatcher's delivery trip
class Trip extends Equatable {
  final String id;
  final String dispatcherId;
  final List<String> orderIds;
  final DateTime startTime;
  final DateTime? endTime;
  final int deliveredCount;
  final int totalOrders;

  const Trip({
    required this.id,
    required this.dispatcherId,
    required this.orderIds,
    required this.startTime,
    this.endTime,
    required this.deliveredCount,
    required this.totalOrders,
  });

  factory Trip.fromMap(Map<String, dynamic> map) {
    return Trip(
      id: map['id'] ?? '',
      dispatcherId: map['dispatcherId'] ?? '',
      orderIds: List<String>.from(map['orderIds'] ?? []),
      startTime: (map['startTime'] as Timestamp).toDate(),
      endTime: map['endTime'] != null
          ? (map['endTime'] as Timestamp).toDate()
          : null,
      deliveredCount: map['deliveredCount'] ?? 0,
      totalOrders: map['totalOrders'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'dispatcherId': dispatcherId,
      'orderIds': orderIds,
      'startTime': Timestamp.fromDate(startTime),
      'endTime': endTime != null ? Timestamp.fromDate(endTime!) : null,
      'deliveredCount': deliveredCount,
      'totalOrders': totalOrders,
    };
  }

  Trip copyWith({
    String? id,
    String? dispatcherId,
    List<String>? orderIds,
    DateTime? startTime,
    DateTime? endTime,
    int? deliveredCount,
    int? totalOrders,
  }) {
    return Trip(
      id: id ?? this.id,
      dispatcherId: dispatcherId ?? this.dispatcherId,
      orderIds: orderIds ?? this.orderIds,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      deliveredCount: deliveredCount ?? this.deliveredCount,
      totalOrders: totalOrders ?? this.totalOrders,
    );
  }

  @override
  List<Object?> get props => [
        id,
        dispatcherId,
        orderIds,
        startTime,
        endTime,
        deliveredCount,
        totalOrders,
      ];
}

enum DispatcherStatus {
  online,
  onDelivery,
  offline,
}

extension DispatcherStatusExtension on DispatcherStatus {
  String get label {
    switch (this) {
      case DispatcherStatus.online:
        return 'Online';
      case DispatcherStatus.onDelivery:
        return 'On Delivery';
      case DispatcherStatus.offline:
        return 'Offline';
    }
  }

  String get value {
    switch (this) {
      case DispatcherStatus.online:
        return 'online';
      case DispatcherStatus.onDelivery:
        return 'on_delivery';
      case DispatcherStatus.offline:
        return 'offline';
    }
  }

  static DispatcherStatus fromString(String value) {
    switch (value) {
      case 'online':
        return DispatcherStatus.online;
      case 'on_delivery':
        return DispatcherStatus.onDelivery;
      default:
        return DispatcherStatus.offline;
    }
  }
}

class DispatcherLocation {
  final double lat;
  final double lng;
  final DateTime lastUpdated;

  const DispatcherLocation({
    required this.lat,
    required this.lng,
    required this.lastUpdated,
  });

  factory DispatcherLocation.fromMap(Map<String, dynamic> map) {
    return DispatcherLocation(
      lat: (map['lat'] ?? 0).toDouble(),
      lng: (map['lng'] ?? 0).toDouble(),
      lastUpdated: (map['lastUpdated'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'lat': lat,
      'lng': lng,
      'lastUpdated': Timestamp.fromDate(lastUpdated),
    };
  }
}

class DispatcherModel extends Equatable {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String vehicle;
  final String vehiclePlate;
  final DispatcherStatus status;
  final int tripsToday;
  final DispatcherLocation? location;
  final String? currentOrderId;
  final List<Trip> trips;

  const DispatcherModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.vehicle,
    required this.vehiclePlate,
    required this.status,
    required this.tripsToday,
    this.location,
    this.currentOrderId,
    this.trips = const [],
  });

  factory DispatcherModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final tripsList = (data['trips'] as List<dynamic>?)
            ?.map((trip) => Trip.fromMap(trip as Map<String, dynamic>))
            .toList() ??
        [];
    return DispatcherModel(
      id: doc.id,
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      email: data['email'] ?? '',
      vehicle: data['vehicle'] ?? '',
      vehiclePlate: data['vehiclePlate'] ?? '',
      status: DispatcherStatusExtension.fromString(data['status'] ?? 'offline'),
      tripsToday: data['tripsToday'] ?? 0,
      location: data['location'] != null
          ? DispatcherLocation.fromMap(data['location'])
          : null,
      currentOrderId: data['currentOrderId'],
      trips: tripsList,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'phone': phone,
      'email': email,
      'vehicle': vehicle,
      'vehiclePlate': vehiclePlate,
      'status': status.value,
      'tripsToday': tripsToday,
      'location': location?.toMap(),
      'currentOrderId': currentOrderId,
      'trips': trips.map((trip) => trip.toMap()).toList(),
    };
  }

  DispatcherModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    String? vehicle,
    String? vehiclePlate,
    DispatcherStatus? status,
    int? tripsToday,
    DispatcherLocation? location,
    String? currentOrderId,
    List<Trip>? trips,
  }) {
    return DispatcherModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      vehicle: vehicle ?? this.vehicle,
      vehiclePlate: vehiclePlate ?? this.vehiclePlate,
      status: status ?? this.status,
      tripsToday: tripsToday ?? this.tripsToday,
      location: location ?? this.location,
      currentOrderId: currentOrderId ?? this.currentOrderId,
      trips: trips ?? this.trips,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        phone,
        email,
        vehicle,
        vehiclePlate,
        status,
        tripsToday,
        location,
        currentOrderId,
        trips,
      ];
}