import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:aquagas_dispatch/data/models/dispatcher_model.dart';

class DispatcherService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'dispatchers';

  // Get all dispatchers stream (real-time)
  Stream<List<DispatcherModel>> getDispatchersStream() {
    return _firestore
        .collection(_collection)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => DispatcherModel.fromFirestore(doc))
            .toList());
  }

  // Get active dispatchers stream (real-time)
  Stream<List<DispatcherModel>> getActiveDispatchersStream() {
    return _firestore
        .collection(_collection)
        .where('status', whereNotIn: ['offline'])
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => DispatcherModel.fromFirestore(doc))
            .toList());
  }

  // Get dispatcher by id
  Future<DispatcherModel?> getDispatcherById(String id) async {
    final doc = await _firestore.collection(_collection).doc(id).get();
    if (!doc.exists) return null;
    return DispatcherModel.fromFirestore(doc);
  }

  // Add new dispatcher
  Future<void> addDispatcher(DispatcherModel dispatcher, {String? password}) async {
    if (password != null && password.isNotEmpty) {
      // Use a secondary app to create user without signing out current admin
      FirebaseApp app = await Firebase.initializeApp(
          name: 'SecondaryApp_${DateTime.now().millisecondsSinceEpoch}',
          options: Firebase.app().options);
      try {
        UserCredential userCredential = await FirebaseAuth.instanceFor(app: app)
            .createUserWithEmailAndPassword(
                email: dispatcher.email, password: password);
        
        await _firestore
            .collection(_collection)
            .doc(userCredential.user!.uid)
            .set(dispatcher.toFirestore());
      } finally {
        await app.delete();
      }
    } else {
      await _firestore
          .collection(_collection)
          .add(dispatcher.toFirestore());
    }
  }

  // Update dispatcher
  Future<void> updateDispatcher(DispatcherModel dispatcher) async {
    await _firestore
        .collection(_collection)
        .doc(dispatcher.id)
        .update(dispatcher.toFirestore());
  }

  // Delete dispatcher
  Future<void> deleteDispatcher(String dispatcherId) async {
    await _firestore.collection(_collection).doc(dispatcherId).delete();
  }

  // Update dispatcher status
  Future<void> updateDispatcherStatus({
    required String dispatcherId,
    required DispatcherStatus status,
  }) async {
    await _firestore.collection(_collection).doc(dispatcherId).update({
      'status': status.value,
    });
  }

  // Update dispatcher location (called from dispatcher mobile app)
  Future<void> updateDispatcherLocation({
    required String dispatcherId,
    required double lat,
    required double lng,
  }) async {
    await _firestore.collection(_collection).doc(dispatcherId).update({
      'location': {
        'lat': lat,
        'lng': lng,
        'lastUpdated': Timestamp.now(),
      },
    });
  }

  // Get pending orders count
  Future<int> getActiveDispatcherCount() async {
    final snapshot = await _firestore
        .collection(_collection)
        .where('status', whereNotIn: ['offline'])
        .get();
    return snapshot.docs.length;
  }

  // Increment trips today
  Future<void> incrementTripsToday(String dispatcherId) async {
    await _firestore.collection(_collection).doc(dispatcherId).update({
      'tripsToday': FieldValue.increment(1),
    });
  }

  // Reset all trips today (call this daily)
  Future<void> resetAllTripsToday() async {
    final snapshot = await _firestore.collection(_collection).get();
    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.update(doc.reference, {'tripsToday': 0});
    }
    await batch.commit();
  }

  // Create a new trip for a dispatcher
  Future<String> createTrip({
    required String dispatcherId,
    required List<String> orderIds,
  }) async {
    final tripRef = _firestore.collection('dispatchers').doc(dispatcherId).collection('trips').doc();
    
    final trip = Trip(
      id: tripRef.id,
      dispatcherId: dispatcherId,
      orderIds: orderIds,
      startTime: DateTime.now(),
      deliveredCount: 0,
      totalOrders: orderIds.length,
    );

    await tripRef.set(trip.toMap());
    
    // Update dispatcher's trips list
    final dispatcher = await getDispatcherById(dispatcherId);
    if (dispatcher != null) {
      final updatedTrips = [...dispatcher.trips, trip];
      await _firestore.collection(_collection).doc(dispatcherId).update({
        'trips': updatedTrips.map((t) => t.toMap()).toList(),
      });
    }

    return tripRef.id;
  }

  // Update trip
  Future<void> updateTrip({
    required String dispatcherId,
    required Trip trip,
  }) async {
    await _firestore
        .collection('dispatchers')
        .doc(dispatcherId)
        .collection('trips')
        .doc(trip.id)
        .update(trip.toMap());

    // Update dispatcher's trips list
    final dispatcher = await getDispatcherById(dispatcherId);
    if (dispatcher != null) {
      final updatedTrips = dispatcher.trips.map((t) => t.id == trip.id ? trip : t).toList();
      await _firestore.collection(_collection).doc(dispatcherId).update({
        'trips': updatedTrips.map((t) => t.toMap()).toList(),
      });
    }
  }

  // Get trips for a dispatcher
  Stream<List<Trip>> getDispatcherTripsStream(String dispatcherId) {
    return _firestore
        .collection('dispatchers')
        .doc(dispatcherId)
        .collection('trips')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Trip.fromMap(doc.data()))
            .toList());
  }

  // Get active trips for a dispatcher
  Stream<List<Trip>> getActiveDispatcherTripsStream(String dispatcherId) {
    return _firestore
        .collection('dispatchers')
        .doc(dispatcherId)
        .collection('trips')
        .where('endTime', isNull: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Trip.fromMap(doc.data()))
            .toList());
  }

  // Complete a trip
  Future<void> completeTrip({
    required String dispatcherId,
    required String tripId,
  }) async {
    final trip = await _firestore
        .collection('dispatchers')
        .doc(dispatcherId)
        .collection('trips')
        .doc(tripId)
        .get();

    if (trip.exists) {
      final tripData = Trip.fromMap(trip.data() as Map<String, dynamic>);
      final completedTrip = tripData.copyWith(endTime: DateTime.now());

      await _firestore
          .collection('dispatchers')
          .doc(dispatcherId)
          .collection('trips')
          .doc(tripId)
          .update(completedTrip.toMap());

      // Update dispatcher's trips list
      final dispatcher = await getDispatcherById(dispatcherId);
      if (dispatcher != null) {
        final updatedTrips = dispatcher.trips.map((t) => t.id == tripId ? completedTrip : t).toList();
        await _firestore.collection(_collection).doc(dispatcherId).update({
          'trips': updatedTrips.map((t) => t.toMap()).toList(),
        });
      }
    }
  }

  // Update trip delivery count
  Future<void> updateTripDeliveryCount({
    required String dispatcherId,
    required String tripId,
    required int deliveredCount,
  }) async {
    final trip = await _firestore
        .collection('dispatchers')
        .doc(dispatcherId)
        .collection('trips')
        .doc(tripId)
        .get();

    if (trip.exists) {
      final tripData = Trip.fromMap(trip.data() as Map<String, dynamic>);
      final updatedTrip = tripData.copyWith(deliveredCount: deliveredCount);

      await _firestore
          .collection('dispatchers')
          .doc(dispatcherId)
          .collection('trips')
          .doc(tripId)
          .update(updatedTrip.toMap());

      // Update dispatcher's trips list
      final dispatcher = await getDispatcherById(dispatcherId);
      if (dispatcher != null) {
        final updatedTrips = dispatcher.trips.map((t) => t.id == tripId ? updatedTrip : t).toList();
        await _firestore.collection(_collection).doc(dispatcherId).update({
          'trips': updatedTrips.map((t) => t.toMap()).toList(),
        });
      }
    }
  }
}