part of 'auth_bloc.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

// Check auth state on app start
class AuthStarted extends AuthEvent {
  const AuthStarted();
}

// Sign in event
class AuthSignInRequested extends AuthEvent {
  final String email;
  final String password;

  const AuthSignInRequested({
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [email, password];
}

// Sign out event
class AuthSignOutRequested extends AuthEvent {
  const AuthSignOutRequested();
}

// Clear error event
class AuthErrorCleared extends AuthEvent {
  const AuthErrorCleared();
}