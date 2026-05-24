# Orders Items & Dispatcher Trips Implementation Guide

## Overview
This implementation adds support for detailed order items and trip management for dispatchers. Now admins can see exactly what items are in each order, and track which orders are grouped into which delivery trips.

---

## Features Added

### 1. **Order Items**
Each order can now contain multiple items with details about quantity, unit, and pricing.

#### OrderItem Model
- **id**: Unique identifier for the item
- **name**: Item name (e.g., "1 Gallon LPG Tank")
- **quantity**: Amount ordered (e.g., 1)
- **unit**: Unit of measurement (e.g., "gallon", "kg", "piece")
- **price**: Cost of the item
- **delivered**: Whether this item has been delivered

#### Updated OrderModel
- Added `items: List<OrderItem>` - List of all items in the order
- Added `tripId: String?` - Optional link to a delivery trip

---

### 2. **Dispatcher Trips**
Dispatchers can now have organized trips, each containing multiple orders.

#### Trip Model
- **id**: Unique trip identifier
- **dispatcherId**: Which dispatcher is on this trip
- **orderIds**: List of order IDs in this trip
- **startTime**: When the trip started
- **endTime**: When the trip ended (null if still active)
- **deliveredCount**: Number of items/orders delivered
- **totalOrders**: Total orders in this trip

#### Updated DispatcherModel
- Added `trips: List<Trip>` - All trips for this dispatcher

---

## Data Models (Updated)

### OrderItem (New)
```dart
class OrderItem extends Equatable {
  final String id;
  final String name;
  final double quantity;
  final String unit;
  final double price;
  final bool delivered;

  // Constructor, factory methods, toMap(), copyWith(), etc.
}
```

### OrderModel (Updated)
```dart
class OrderModel extends Equatable {
  // ... existing fields ...
  final List<OrderItem> items;  // NEW
  final String? tripId;         // NEW
  
  // Constructor and methods updated to support items and tripId
}
```

### Trip (New)
```dart
class Trip extends Equatable {
  final String id;
  final String dispatcherId;
  final List<String> orderIds;
  final DateTime startTime;
  final DateTime? endTime;
  final int deliveredCount;
  final int totalOrders;

  // Constructor, factory methods, toMap(), copyWith(), etc.
}
```

### DispatcherModel (Updated)
```dart
class DispatcherModel extends Equatable {
  // ... existing fields ...
  final List<Trip> trips;  // NEW
  
  // Constructor and methods updated to support trips
}
```

---

## Service Methods (New)

### OrderService (New Methods)

#### Add Items to Order
```dart
Future<void> addItemsToOrder({
  required String orderId,
  required List<OrderItem> items,
})
```
Adds items to an existing order.

#### Update Item in Order
```dart
Future<void> updateItemInOrder({
  required String orderId,
  required String itemId,
  required OrderItem updatedItem,
})
```
Updates a specific item in an order.

#### Remove Item from Order
```dart
Future<void> removeItemFromOrder({
  required String orderId,
  required String itemId,
})
```
Removes an item from an order.

#### Get Orders by Trip
```dart
Stream<List<OrderModel>> getOrdersByTripId(String tripId)
```
Gets all orders assigned to a specific trip.

#### Assign Order to Trip
```dart
Future<void> assignOrderToTrip({
  required String orderId,
  required String tripId,
})
```
Links an order to a delivery trip.

---

### DispatcherService (New Methods)

#### Create Trip
```dart
Future<String> createTrip({
  required String dispatcherId,
  required List<String> orderIds,
})
```
Creates a new trip for a dispatcher with multiple orders.

#### Update Trip
```dart
Future<void> updateTrip({
  required String dispatcherId,
  required Trip trip,
})
```
Updates trip details.

#### Get Dispatcher Trips
```dart
Stream<List<Trip>> getDispatcherTripsStream(String dispatcherId)
```
Real-time stream of all trips for a dispatcher.

#### Get Active Dispatcher Trips
```dart
Stream<List<Trip>> getActiveDispatcherTripsStream(String dispatcherId)
```
Real-time stream of only active trips (not completed).

#### Complete Trip
```dart
Future<void> completeTrip({
  required String dispatcherId,
  required String tripId,
})
```
Marks a trip as completed and records end time.

#### Update Trip Delivery Count
```dart
Future<void> updateTripDeliveryCount({
  required String dispatcherId,
  required String tripId,
  required int deliveredCount,
})
```
Updates the count of delivered items in a trip.

---

## UI Updates

### Orders Page (`orders_page.dart`)
- **New Column**: "Items" - Shows number of items in order
- **Expandable Display**: Click on items to see detailed list
- Shows item name, quantity, and unit
- Color-coded in green for visibility

Example: "2 items" → Click to expand → Shows:
```
• 1 gallon - LPG Tank
• 2 kg - Water Tank
```

### Dispatchers Page (`dispatchers_page.dart`)
- **New Column**: "Active Trips" - Shows number of ongoing delivery trips
- Real-time updates showing active vs completed trips
- Format: "X active" (e.g., "2 active")

---

## Database Structure

### Firestore Collections

#### orders (updated)
```json
{
  "customer": "John Doe",
  "customerAddress": "123 Main St",
  "customerPhone": "+1234567890",
  "product": "lpg",
  "status": "on_the_way",
  "time": Timestamp,
  "amount": 500.00,
  "dispatcherId": "dispatcher_id",
  "dispatcherName": "Juan Cruz",
  "items": [
    {
      "id": "item_1",
      "name": "1 Gallon LPG Tank",
      "quantity": 1,
      "unit": "gallon",
      "price": 300,
      "delivered": false
    },
    {
      "id": "item_2",
      "name": "Water Tank",
      "quantity": 2,
      "unit": "kg",
      "price": 100,
      "delivered": false
    }
  ],
  "tripId": "trip_xyz"
}
```

#### dispatchers (updated)
```json
{
  "name": "Juan Cruz",
  "phone": "+1234567890",
  "email": "juan@example.com",
  "vehicle": "Honda Civic",
  "vehiclePlate": "ABC-1234",
  "status": "on_delivery",
  "tripsToday": 3,
  "location": {...},
  "currentOrderId": "order_123",
  "trips": [
    {
      "id": "trip_1",
      "dispatcherId": "dispatcher_1",
      "orderIds": ["order_1", "order_2", "order_3"],
      "startTime": Timestamp,
      "endTime": null,
      "deliveredCount": 1,
      "totalOrders": 3
    }
  ]
}
```

#### dispatchers/{dispatcherId}/trips (new subcollection)
```json
{
  "id": "trip_1",
  "dispatcherId": "dispatcher_1",
  "orderIds": ["order_1", "order_2"],
  "startTime": Timestamp,
  "endTime": null,
  "deliveredCount": 1,
  "totalOrders": 2
}
```

---

## Usage Examples

### Example 1: Create Order with Items

```dart
// Create order items
final items = [
  OrderItem(
    id: 'item_1',
    name: '1 Gallon LPG Tank',
    quantity: 1,
    unit: 'gallon',
    price: 300,
  ),
  OrderItem(
    id: 'item_2',
    name: '2kg Water Tank',
    quantity: 1,
    unit: 'piece',
    price: 200,
  ),
];

// Create order with items
final order = OrderModel(
  id: 'order_1',
  customer: 'John Doe',
  customerAddress: '123 Main St',
  customerPhone: '+1234567890',
  product: ProductType.lpg,
  status: OrderStatus.pending,
  time: DateTime.now(),
  amount: 500,
  items: items,
);

// Save to database
orderService.addOrder(order);
```

### Example 2: Create Delivery Trip

```dart
// Create a trip for a dispatcher
final tripId = await dispatcherService.createTrip(
  dispatcherId: 'dispatcher_1',
  orderIds: ['order_1', 'order_2', 'order_3'],
);

// Assign orders to trip
await orderService.assignOrderToTrip(
  orderId: 'order_1',
  tripId: tripId,
);
```

### Example 3: Complete Trip

```dart
// When dispatcher completes delivery
await dispatcherService.completeTrip(
  dispatcherId: 'dispatcher_1',
  tripId: 'trip_1',
);

// Update delivered count
await dispatcherService.updateTripDeliveryCount(
  dispatcherId: 'dispatcher_1',
  tripId: 'trip_1',
  deliveredCount: 3,
);
```

---

## Integration Checklist

- [x] Added `OrderItem` class to `order_model.dart`
- [x] Updated `OrderModel` with items and tripId fields
- [x] Added `Trip` class to `dispatcher_model.dart`
- [x] Updated `DispatcherModel` with trips field
- [x] Added item management methods to `OrderService`
- [x] Added trip management methods to `DispatcherService`
- [x] Updated Orders page UI with Items column
- [x] Updated Dispatchers page UI with Active Trips column
- [ ] *TODO*: Add BLoC events/states for item and trip operations
- [ ] *TODO*: Create dedicated pages for managing items and trips
- [ ] *TODO*: Add validation and error handling in UI

---

## Next Steps

1. **Update BLoCs**: Add new events and states in `OrderBloc` and `DispatcherBloc` for item and trip operations
2. **Add Item Management UI**: Create dialogs to add/edit/remove items from orders
3. **Add Trip Management UI**: Create a dedicated trip management interface
4. **Testing**: Add unit and integration tests for new models and services
5. **Error Handling**: Implement comprehensive error handling and user feedback

---

## Notes

- Items and trips are stored as nested objects in Firestore for simplicity
- For large-scale applications, consider normalizing into separate collections
- Trip data is also stored in a subcollection for better scalability
- All timestamps are stored as Firestore Timestamps
- Active trips are identified by having `endTime == null`

