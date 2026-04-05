import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'screens/login_screen.dart';
import 'screens/vendor_order_screen.dart' as vendor_screen;
import 'screens/operator_orders_screen.dart' as operator_screen;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>(create: (_) => AuthService()),
      ],
      child: MaterialApp(
        title: 'Canteen App',
        theme: ThemeData(primarySwatch: Colors.blue),
        initialRoute: '/',
        routes: {
          '/': (ctx) => LoginScreen(),
          '/vendor': (ctx) => vendor_screen.VendorOrderScreen(),
          '/operator': (ctx) => operator_screen.OperatorOrdersScreen() as Widget
        },
      ),
    );
  }
}
