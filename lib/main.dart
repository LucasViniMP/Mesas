import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:myapp/providers/order_provider.dart';
import 'package:myapp/providers/table_provider.dart';
import 'package:myapp/screens/clerk_screen.dart';
import 'package:myapp/screens/kitchen_screen.dart';
import 'package:myapp/screens/login_screen.dart';
import 'package:myapp/screens/new_order_screen.dart';
import 'package:myapp/screens/table_details_screen.dart';
import 'package:myapp/screens/waiter_screen.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(const MyApp());
}

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/waiter',
      builder: (context, state) => const WaiterScreen(),
    ),
    GoRoute(
      path: '/waiter/table/:tableId',
      builder: (context, state) => TableDetailsScreen(
        tableId: state.pathParameters['tableId']!,
      ),
    ),
    GoRoute(
      path: '/waiter/table/:tableId/new_order',
      builder: (context, state) => NewOrderScreen(
        tableId: state.pathParameters['tableId']!,
      ),
    ),
    GoRoute(
      path: '/kitchen',
      builder: (context, state) => const KitchenScreen(),
    ),
    GoRoute(
      path: '/clerk',
      builder: (context, state) => const ClerkScreen(),
    ),
  ],
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TableProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
      ],
      child: MaterialApp.router(
        title: 'Restaurant App',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.deepPurple,
            foregroundColor: Colors.white,
          ),
          textTheme: GoogleFonts.latoTextTheme(),
        ),
        routerConfig: _router,
      ),
    );
  }
}
