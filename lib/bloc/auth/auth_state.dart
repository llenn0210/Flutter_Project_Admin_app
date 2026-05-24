part of 'auth_bloc.dart';

enum AuthStatus {
  initial,
  authenticated,
  unauthenticated,
  loading,
  error,
}

class AuthState extends Equatable {
  final AuthStatus status;
  final AdminModel? admin;
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.initial,
    this.admin,
    this.errorMessage,
  });

  // Initial state
  factory AuthState.initial() => const AuthState(
        status: AuthStatus.initial,
      );

  // Loading state
  factory AuthState.loading() => const AuthState(
        status: AuthStatus.loading,
      );

  // Authenticated state
  factory AuthState.authenticated(AdminModel admin) => AuthState(
        status: AuthStatus.authenticated,
        admin: admin,
      );

  // Unauthenticated state
  factory AuthState.unauthenticated() => const AuthState(
        status: AuthStatus.unauthenticated,
      );

  // Error state
  factory AuthState.error(String message) => AuthState(
        status: AuthStatus.error,
        errorMessage: message,
      );

  AuthState copyWith({
    AuthStatus? status,
    AdminModel? admin,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      admin: admin ?? this.admin,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, admin, errorMessage];
}