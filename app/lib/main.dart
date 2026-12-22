import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'providers/cart_provider.dart';
import 'providers/catalog_provider.dart';
import 'providers/filters_provider.dart';
import 'providers/nav_provider.dart';
import 'providers/saved_provider.dart';
import 'providers/session_provider.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/order_service.dart';
import 'services/product_service.dart';
import 'theme/app_theme.dart';

final navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final api = ApiClient();
  final authService = AuthService(api);
  final productService = ProductService(api);
  final orderService = OrderService(api);

  final session = SessionProvider(api, authService);
  final catalog = CatalogProvider(productService);
  final cart = CartProvider();
  final saved = SavedProvider();
  final filters = FiltersProvider();
  final nav = NavProvider();

  // Logging out clears the token (SessionProvider), then everything user-specific.
  session.onLoggedOut = () {
    navigatorKey.currentState?.popUntil((r) => r.isFirst);
    cart.clear();
    filters.reset();
    catalog.clear();
    nav.tab = 0;
  };

  await Future.wait([session.init(), saved.init()]);

  runApp(
    MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: api),
        Provider<AuthService>.value(value: authService),
        Provider<ProductService>.value(value: productService),
        Provider<OrderService>.value(value: orderService),
        ChangeNotifierProvider<SessionProvider>.value(value: session),
        ChangeNotifierProvider<CatalogProvider>.value(value: catalog),
        ChangeNotifierProvider<CartProvider>.value(value: cart),
        ChangeNotifierProvider<SavedProvider>.value(value: saved),
        ChangeNotifierProvider<FiltersProvider>.value(value: filters),
        ChangeNotifierProvider<NavProvider>.value(value: nav),
      ],
      child: const CampusMartApp(),
    ),
  );
}

class CampusMartApp extends StatelessWidget {
  const CampusMartApp({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    return MaterialApp(
      title: 'Student Marketplace',
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      theme: buildTheme(),
      home: Consumer<SessionProvider>(
        builder: (context, session, _) {
          if (!session.ready) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator(color: AppColors.green)),
            );
          }
          return session.isLoggedIn ? const HomeShell() : const LoginScreen();
        },
      ),
    );
  }
}
