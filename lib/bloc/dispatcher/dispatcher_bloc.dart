import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:aquagas_dispatch/data/models/dispatcher_model.dart';
import 'package:aquagas_dispatch/data/services/dispatcher_service.dart';

part 'dispatcher_event.dart';
part 'dispatcher_state.dart';

class DispatcherBloc extends Bloc<DispatcherEvent, DispatcherState> {
  final DispatcherService _dispatcherService;
  StreamSubscription<List<DispatcherModel>>? _dispatchersSubscription;

  DispatcherBloc({required DispatcherService dispatcherService})
      : _dispatcherService = dispatcherService,
        super(DispatcherState.initial()) {
    on<DispatchersLoadRequested>(_onDispatchersLoadRequested);
    on<DispatcherAddRequested>(_onDispatcherAddRequested);
    on<DispatcherUpdateRequested>(_onDispatcherUpdateRequested);
    on<DispatcherDeleteRequested>(_onDispatcherDeleteRequested);
    on<DispatcherStatusUpdateRequested>(_onDispatcherStatusUpdateRequested);
    on<DispatcherMessagesCleared>(_onDispatcherMessagesCleared);
  }

  // Load dispatchers with real-time stream
  Future<void> _onDispatchersLoadRequested(
    DispatchersLoadRequested event,
    Emitter<DispatcherState> emit,
  ) async {
    emit(DispatcherState.initial().copyWith(
      status: DispatcherStateStatus.loading,
    ));
    await emit.forEach<List<DispatcherModel>>(
      _dispatcherService.getDispatchersStream(),
      onData: (dispatchers) => state.copyWith(
        status: DispatcherStateStatus.loaded,
        dispatchers: dispatchers,
      ),
      onError: (error, _) => state.copyWith(
        status: DispatcherStateStatus.error,
        errorMessage: 'Failed to load dispatchers: $error',
      ),
    );
  }

  // Add dispatcher
  Future<void> _onDispatcherAddRequested(
    DispatcherAddRequested event,
    Emitter<DispatcherState> emit,
  ) async {
    try {
      await _dispatcherService.addDispatcher(event.dispatcher, password: event.password);
      emit(state.copyWith(
        status: DispatcherStateStatus.success,
        successMessage: 'Dispatcher added successfully!',
      ));
    } catch (e) {
      emit(state.copyWith(
        status: DispatcherStateStatus.error,
        errorMessage: 'Failed to add dispatcher: $e',
      ));
    }
  }

  // Update dispatcher
  Future<void> _onDispatcherUpdateRequested(
    DispatcherUpdateRequested event,
    Emitter<DispatcherState> emit,
  ) async {
    try {
      await _dispatcherService.updateDispatcher(event.dispatcher);
      emit(state.copyWith(
        status: DispatcherStateStatus.success,
        successMessage: 'Dispatcher updated successfully!',
      ));
    } catch (e) {
      emit(state.copyWith(
        status: DispatcherStateStatus.error,
        errorMessage: 'Failed to update dispatcher: $e',
      ));
    }
  }

  // Delete dispatcher
  Future<void> _onDispatcherDeleteRequested(
    DispatcherDeleteRequested event,
    Emitter<DispatcherState> emit,
  ) async {
    try {
      await _dispatcherService.deleteDispatcher(event.dispatcherId);
      emit(state.copyWith(
        status: DispatcherStateStatus.success,
        successMessage: 'Dispatcher deleted successfully!',
      ));
    } catch (e) {
      emit(state.copyWith(
        status: DispatcherStateStatus.error,
        errorMessage: 'Failed to delete dispatcher: $e',
      ));
    }
  }

  // Update dispatcher status
  Future<void> _onDispatcherStatusUpdateRequested(
    DispatcherStatusUpdateRequested event,
    Emitter<DispatcherState> emit,
  ) async {
    try {
      await _dispatcherService.updateDispatcherStatus(
        dispatcherId: event.dispatcherId,
        status: event.status,
      );
      emit(state.copyWith(
        status: DispatcherStateStatus.success,
        successMessage: 'Status updated successfully!',
      ));
    } catch (e) {
      emit(state.copyWith(
        status: DispatcherStateStatus.error,
        errorMessage: 'Failed to update status: $e',
      ));
    }
  }

  // Clear messages
  void _onDispatcherMessagesCleared(
    DispatcherMessagesCleared event,
    Emitter<DispatcherState> emit,
  ) {
    emit(state.copyWith(
      status: DispatcherStateStatus.loaded,
      errorMessage: null,
      successMessage: null,
    ));
  }

  @override
  Future<void> close() {
    _dispatchersSubscription?.cancel();
    return super.close();
  }
}