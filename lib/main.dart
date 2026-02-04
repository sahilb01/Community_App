import 'package:anand_ms_main/screens/forms/AddingExPresident.dart';
import 'package:anand_ms_main/screens/guest/GuestExPresidentList.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:anand_ms_main/screens/guest/Just_view.dart';
import 'package:anand_ms_main/screens/other/SplashScreen.dart';
import 'package:anand_ms_main/screens/guest/guesthiddenDrawer.dart';
import 'package:anand_ms_main/screens/admin/home_screen.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:anand_ms_main/providers/AdProvider.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MobileAds.instance.initialize();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AdProvider()),
      ],
      child: MaterialApp(
        home: const Splashscreen(),
        routes: {
          'admin_home': (context) => const AdminHomeScreen(),
          'guest_homeScreen': (context) => const GuestHomeScreen(),
          'guest_hidden': (context) => const guestHiddenDrawer(),
          '/presidents': (context) => const GuestExPresidentList(),
          '/add-president': (context) => const ExPresidentDetails(),
        },
      ),
    );
  }
}
