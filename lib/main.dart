import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_routes.dart';
import 'core/constants/app_theme.dart';
import 'core/localization/app_localizations.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/chat_provider.dart';
import 'providers/order_provider.dart';
import 'providers/product_provider.dart';
import 'providers/user_provider.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/customer/home_screen.dart';
import 'screens/customer/cart_screen.dart';
import 'screens/customer/checkout_screen.dart';
import 'screens/customer/order_history_screen.dart';
import 'screens/customer/order_tracking_screen.dart';
import 'screens/customer/profile_screen.dart';
import 'screens/customer/product_detail_screen.dart';
import 'screens/driver/delivery_dashboard_screen.dart';
import 'screens/driver/delivery_order_detail_screen.dart';
import 'screens/driver/delivery_map_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/admin/admin_orders_screen.dart';
import 'screens/admin/admin_order_detail_screen.dart';
import 'screens/admin/admin_users_screen.dart';
import 'screens/admin/admin_products_screen.dart';
import 'screens/admin/admin_add_edit_product_screen.dart';
import 'screens/admin/admin_analytics_screen.dart';
import 'screens/shared/chat_screen.dart';

bool _firebaseReady = false;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
    _firebaseReady = true;
  } catch (_) {
    // Firebase not configured yet — UI will show a setup banner
  }
  runApp(const BazaarToDoorApp());
}

class BazaarToDoorApp extends StatefulWidget {
  const BazaarToDoorApp({super.key});

  static _BazaarToDoorAppState? of(BuildContext context) =>
      context.findAncestorStateOfType<_BazaarToDoorAppState>();

  @override
  State<BazaarToDoorApp> createState() => _BazaarToDoorAppState();
}

class _BazaarToDoorAppState extends State<BazaarToDoorApp> {
  Locale _locale = const Locale('en');

  void setLocale(Locale locale) => setState(() => _locale = locale);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProxyProvider<AuthProvider, OrderProvider>(
          create: (_) => OrderProvider(),
          update: (_, auth, order) => order!..updateUser(auth.user),
        ),
        ChangeNotifierProxyProvider<AuthProvider, UserProvider>(
          create: (_) => UserProvider(),
          update: (_, auth, user) => user!..updateUser(auth.user),
        ),
      ],
      child: MaterialApp(
        title: 'Bazaar2Door',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        locale: _locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => _firebaseReady
            ? child!
            : Banner(
                message: 'Firebase not configured',
                location: BannerLocation.topStart,
                color: Colors.orange,
                child: child!,
              ),
        initialRoute: AppRoutes.splash,
        routes: {
          AppRoutes.splash: (_) => const SplashScreen(),
          AppRoutes.login: (_) => const LoginScreen(),
          AppRoutes.register: (_) => const RegisterScreen(),
          AppRoutes.forgotPassword: (_) => const ForgotPasswordScreen(),
          // Customer
          AppRoutes.home: (_) => const HomeScreen(),
          AppRoutes.cartScreen: (_) => const CartScreen(),
          AppRoutes.checkout: (_) => const CheckoutScreen(),
          AppRoutes.orderHistory: (_) => const OrderHistoryScreen(),
          AppRoutes.orderTracking: (_) => const OrderTrackingScreen(),
          AppRoutes.profileScreen: (_) => const ProfileScreen(),
          AppRoutes.productDetail: (_) => const ProductDetailScreen(),
          // Driver
          AppRoutes.deliveryDashboard: (_) => const DeliveryDashboardScreen(),
          AppRoutes.deliveryOrderDetail: (_) => const DeliveryOrderDetailScreen(),
          '/delivery/map': (_) => const DeliveryMapScreen(),
          // Admin
          AppRoutes.adminDashboard: (_) => const AdminDashboardScreen(),
          AppRoutes.adminOrders: (_) => const AdminOrdersScreen(),
          AppRoutes.adminOrderDetail: (_) => const AdminOrderDetailScreen(),
          AppRoutes.adminUsers: (_) => const AdminUsersScreen(),
          AppRoutes.adminProducts: (_) => const AdminProductsScreen(),
          AppRoutes.adminAddProduct: (_) => const AdminAddEditProductScreen(),
          AppRoutes.adminAnalytics: (_) => const AdminAnalyticsScreen(),
          // Shared
          '/chat': (_) => const ChatScreen(),
        },
      ),
    );
  }
}
