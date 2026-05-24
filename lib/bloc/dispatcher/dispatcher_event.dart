part of 'dispatcher_bloc.dart';

abstract class DispatcherEvent extends Equatable {
  const DispatcherEvent();

  @override
  List<Object?> get props => [];
}

// Load all dispatchers
class DispatchersLoadRequested extends DispatcherEvent {
  const DispatchersLoadRequested();
}

// Add dispatcher
class DispatcherAddRequested extends DispatcherEvent {
  final DispatcherModel dispatcher;
  final String password;

  const DispatcherAddRequested({required this.dispatcher, required this.password});

  @override
  List<Object?> get props => [dispatcher, password];
}

// Update dispatcher
class DispatcherUpdateRequested extends DispatcherEvent {
  final DispatcherModel dispatcher;

  const DispatcherUpdateRequested({required this.dispatcher});

  @override
  List<Object?> get props => [dispatcher];
}

// Delete dispatcher
class DispatcherDeleteRequested extends DispatcherEvent {
  final String dispatcherId;

  const DispatcherDeleteRequested({required this.dispatcherId});

  @override
  List<Object?> get props => [dispatcherId];
}

// Update dispatcher status
class DispatcherStatusUpdateRequested extends DispatcherEvent {
  final String dispatcherId;
  final DispatcherStatus status;

  const DispatcherStatusUpdateRequested({
    required this.dispatcherId,
    required this.status,
  });

  @override
  List<Object?> get props => [dispatcherId, status];
}

// Clear messages
class DispatcherMessagesCleared extends DispatcherEvent {
  const DispatcherMessagesCleared();
}