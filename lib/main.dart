import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:aquagas_dispatch/bloc/auth/auth_bloc.dart';
import 'package:aquagas_dispatch/bloc/order/order_bloc.dart';
import 'package:aquagas_dispatch/bloc/dispatcher/dispatcher_bloc.dart';
import 'package:aquagas_dispatch/core/router/app_router.dart';
import 'package:aquagas_dispatch/core/theme/app_theme.dart';
import 'package:aquagas_dispatch/data/services/auth_service.dart';
import 'package:aquagas_dispatch/data/services/order_service.dart';
import 'package:aquagas_dispatch/data/services/dispatcher_service.dart';
import 'package:aquagas_dispatch/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  print('🚀 App starting...');

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('✅ Firebase initialized');
  } catch (e) {
    print('❌ Firebase error: $e');
  }

  print('🏃 Running app...');
  runApp(const AquaGasApp());
}

class AquaGasApp extends StatefulWidget {
  const AquaGasApp({super.key});

  @override
  State<AquaGasApp> createState() => _AquaGasAppState();
}

class _AquaGasAppState extends State<AquaGasApp> {
  late final AuthBloc _authBloc;
  late final OrderBloc _orderBloc;
  late final DispatcherBloc _dispatcherBloc;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();

    // Initialize services
    final authService = AuthService();
    final orderService = OrderService();
    final dispatcherService = DispatcherService();

    // Initialize blocs
    _authBloc = AuthBloc(authService: authService)
      ..add(const AuthStarted());

    _orderBloc = OrderBloc(orderService: orderService)
      ..add(const OrdersLoadRequested());

    _dispatcherBloc = DispatcherBloc(dispatcherService: dispatcherService)
      ..add(const DispatchersLoadRequested());

    // Initialize router with auth bloc
    _router = createAppRouter(_authBloc);
  }

  @override
  void dispose() {
    _authBloc.close();
    _orderBloc.close();
    _dispatcherBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _authBloc),
        BlocProvider.value(value: _orderBloc),
        BlocProvider.value(value: _dispatcherBloc),
      ],
      child: MaterialApp.router(
        title: 'AquaGas Dispatch',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        routerConfig: _router,
      ),
    );
  }
}