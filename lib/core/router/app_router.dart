import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:aquagas_dispatch/bloc/auth/auth_bloc.dart';
import 'package:aquagas_dispatch/views/auth/login_page.dart';
import 'package:aquagas_dispatch/views/dashboard/dashboard_shell.dart';
import 'package:aquagas_dispatch/views/dashboard/overview/overview_page.dart';
import 'package:aquagas_dispatch/views/dashboard/orders/orders_page.dart';
import 'package:aquagas_dispatch/views/dashboard/dispatchers/dispatchers_page.dart';
import 'package:aquagas_dispatch/views/dashboard/live_map/live_map_page.dart';

// Route Names
class AppRoutes {
  static const String login = '/login';
  static const String overview = '/overview';
  static const String orders = '/orders';
  static const String dispatchers = '/dispatchers';
  static const String liveMap = '/live-map';
}

GoRouter createAppRouter(AuthBloc authBloc) {
  return GoRouter(
    initialLocation: AppRoutes.login,
    debugLogDiagnostics: true,
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    redirect: (context, state) {
      final authState = authBloc.state;
      
      // If still loading, don't redirect yet
      if (authState.status == AuthStatus.initial ||
          authState.status == AuthStatus.loading) {
        return null;
      }

      final isLoggedIn = authState.status == AuthStatus.authenticated;
      final isGoingToLogin = state.matchedLocation == AppRoutes.login;

      // Not logged in → go to login
      if (!isLoggedIn && !isGoingToLogin) {
        return AppRoutes.login;
      }

      // Logged in and going to login → go to overview
      if (isLoggedIn && isGoingToLogin) {
        return AppRoutes.overview;
      }

      return null;
    },
    routes: [
      // Login Route
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),

      // Dashboard Routes (no shell, flat structure)
      GoRoute(
        path: AppRoutes.overview,
        name: 'overview',
        builder: (context, state) => const DashboardShell(
          child: OverviewPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.orders,
        name: 'orders',
        builder: (context, state) => const DashboardShell(
          child: OrdersPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.dispatchers,
        name: 'dispatchers',
        builder: (context, state) => const DashboardShell(
          child: DispatchersPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.liveMap,
        name: 'liveMap',
        builder: (context, state) => const DashboardShell(
          child: LiveMapPage(),
        ),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.error}'),
      ),
    ),
  );
}

// Helper class to refresh router on auth state changes
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
          (dynamic _) => notifyListeners(),
        );
  }

  late final dynamic _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}