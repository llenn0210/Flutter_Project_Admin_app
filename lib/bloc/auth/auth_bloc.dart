import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:aquagas_dispatch/data/models/admin_model.dart';
import 'package:aquagas_dispatch/data/services/auth_service.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService _authService;
  StreamSubscription<User?>? _authSubscription;

  AuthBloc({required AuthService authService})
      : _authService = authService,
        super(AuthState.initial()) {
    on<AuthStarted>(_onAuthStarted);
    on<AuthSignInRequested>(_onSignInRequested);
    on<AuthSignOutRequested>(_onSignOutRequested);
    on<AuthErrorCleared>(_onErrorCleared);
  }

  // Listen to Firebase auth state changes
  Future<void> _onAuthStarted(
    AuthStarted event,
    Emitter<AuthState> emit,
  ) async {
    await emit.forEach<User?>(
      _authService.authStateChanges,
      onData: (user) {
        if (user == null) {
          return AuthState.unauthenticated();
        }
        // Keep current admin data if already authenticated
        return state.admin != null
            ? AuthState.authenticated(state.admin!)
            : AuthState.loading();
      },
    );
  }

  // Handle sign in
  Future<void> _onSignInRequested(
    AuthSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthState.loading());
    try {
      final admin = await _authService.signIn(
        email: event.email,
        password: event.password,
      );
      if (admin != null) {
        emit(AuthState.authenticated(admin));
      } else {
        emit(AuthState.error('Login failed. Please try again.'));
      }
    } catch (e) {
      emit(AuthState.error(
        e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }

  // Handle sign out
  Future<void> _onSignOutRequested(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _authService.signOut();
    emit(AuthState.unauthenticated());
  }

  // Clear error
  void _onErrorCleared(
    AuthErrorCleared event,
    Emitter<AuthState> emit,
  ) {
    emit(state.copyWith(
      status: AuthStatus.unauthenticated,
      errorMessage: null,
    ));
  }

  @override
  Future<void> close() {
    _authSubscription?.cancel();
    return super.close();
  }
}