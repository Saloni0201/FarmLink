import 'package:farmlink/assign_deliveries.dart';
import 'package:farmlink/cart_screen.dart';
import 'package:farmlink/order_history.dart';
import 'package:farmlink/schedule_delivery.dart';
import 'package:flutter/material.dart';
import 'package:farmlink/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'splash_screen.dart';
import 'signup.dart';
import 'login.dart';
import 'forgot_password.dart';
import 'user_profile.dart';
import 'home_screen.dart';
import 'manage_orders.dart';
import 'manage_inventory.dart';
import 'add_product.dart';
import 'package:provider/provider.dart';
import 'payment_provider.dart';
import 'cart_provider.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FirebaseMessaging messaging = FirebaseMessaging.instance;

  NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  // Get the FCM token
  String? token = await messaging.getToken();
  print("FCM Token: $token");

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => CartProvider()),
        ChangeNotifierProvider(create: (context) => PaymentProvider()),
      ],
      // Providing CartProvider
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        routes: {
          '/splash screen': (context) => const SplashScreen(),
          '/signup': (context) => const Signup(),
          '/login': (context) => const Login(),
          '/forgot password': (context) => const ForgotPassword(),
          '/user profile': (context) => const UserProfile(),
          '/home': (context) => const HomeScreen(),
          '/edit profile': (context) => const UserProfile(),
          '/cart': (context) => const CartScreen(),
          '/manage orders': (context) => const ManageOrders(),
          '/manage inventory': (context) => const ManageInventory(),
          '/add product': (context) => const AddProduct(),
          '/logout': (context) => const Login(),
        },
        title: 'FarmLink',
        theme: ThemeData(
          colorSchemeSeed: Colors.green,
          scaffoldBackgroundColor: Theme.of(context).colorScheme.onPrimary,
          appBarTheme: const AppBarTheme(
              toolbarHeight: 60.0,
              centerTitle: true,
              titleTextStyle: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  fontFamily: 'Roboto',
                  color: Colors.white)),
          elevatedButtonTheme: ElevatedButtonThemeData(
              style: ButtonStyle(
            foregroundColor: MaterialStateProperty.all(Colors.white),
            minimumSize: MaterialStateProperty.all(const Size(100, 48)),
            padding: MaterialStateProperty.all(
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0)),
            textStyle: MaterialStateProperty.all(
              Theme.of(context).textTheme.bodySmall,
            ),
          )),
          iconTheme: const IconThemeData(size: 16),
          snackBarTheme: SnackBarThemeData(
              backgroundColor: Theme.of(context).colorScheme.tertiary,
              contentTextStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Roboto',
                  color: Colors.white)),
          textTheme: const TextTheme(
              bodyMedium: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                fontFamily: 'Roboto',
              ),
              bodyLarge: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  fontFamily: 'Roboto'),
              bodySmall: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.normal,
                fontFamily: 'Roboto',
              )),
        ),
        home: SplashScreen());
  }
}
