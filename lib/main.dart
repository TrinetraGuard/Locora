import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:locora/screens/location_permission_screen.dart';
import 'package:locora/splash/splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp();

  // Initialize Google Mobile Ads SDK
  await MobileAds.instance.initialize();

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _locationPermissionGranted = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkLocationPermission();
  }

  Future<void> _checkLocationPermission() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final hasPermission = prefs.getBool('location_permission_granted') ?? false;

      setState(() {
        _locationPermissionGranted = hasPermission;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _locationPermissionGranted = false;
        _isLoading = false;
      });
    }
  }

  void _onLocationGranted() {
    setState(() {
      _locationPermissionGranted = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Locora App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        scaffoldBackgroundColor: Colors.grey[100],
        useMaterial3: true,
      ),
      home: _isLoading
          ? const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            )
          : _locationPermissionGranted
              ? const SplashScreen()
              : LocationPermissionScreen(onLocationGranted: _onLocationGranted),
    );
  }
}
