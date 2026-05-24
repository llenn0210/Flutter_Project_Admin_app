part of 'dispatcher_bloc.dart';

enum DispatcherStateStatus {
  initial,
  loading,
  loaded,
  error,
  success,
}

class DispatcherState extends Equatable {
  final DispatcherStateStatus status;
  final List<DispatcherModel> dispatchers;
  final String? errorMessage;
  final String? successMessage;

  const DispatcherState({
    this.status = DispatcherStateStatus.initial,
    this.dispatchers = const [],
    this.errorMessage,
    this.successMessage,
  });

  factory DispatcherState.initial() => const DispatcherState(
        status: DispatcherStateStatus.initial,
      );

  // Active dispatchers getter
  List<DispatcherModel> get activeDispatchers => dispatchers
      .where((d) => d.status != DispatcherStatus.offline)
      .toList();

  // Online dispatchers getter
  List<DispatcherModel> get onlineDispatchers => dispatchers
      .where((d) => d.status == DispatcherStatus.online)
      .toList();

  // On delivery dispatchers getter
  List<DispatcherModel> get onDeliveryDispatchers => dispatchers
      .where((d) => d.status == DispatcherStatus.onDelivery)
      .toList();

  // Offline dispatchers getter
  List<DispatcherModel> get offlineDispatchers => dispatchers
      .where((d) => d.status == DispatcherStatus.offline)
      .toList();

  // Active count getter
  int get activeCount => activeDispatchers.length;

  DispatcherState copyWith({
    DispatcherStateStatus? status,
    List<DispatcherModel>? dispatchers,
    String? errorMessage,
    String? successMessage,
  }) {
    return DispatcherState(
      status: status ?? this.status,
      dispatchers: dispatchers ?? this.dispatchers,
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        dispatchers,
        errorMessage,
        successMessage,
      ];
}