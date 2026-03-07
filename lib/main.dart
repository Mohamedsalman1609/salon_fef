import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'theme/app_theme.dart';
import 'services/storage_service.dart';
import 'services/auth_service.dart';
import 'providers/billing_provider.dart';
import 'providers/admin_provider.dart';
import 'screens/billing_screen.dart';

void main() async {
  try {
    await runZonedGuarded(() async {
      FlutterError.onError = (details) {
        FlutterError.dumpErrorToConsole(details);
      };

      WidgetsFlutterBinding.ensureInitialized();

      // Initialize Hive
      await Hive.initFlutter();

      // Set preferred orientations (tablet landscape)
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
        DeviceOrientation.portraitUp,
      ]);

      // Initialize services
      final storageService = StorageService();
      await storageService.init();

      final authService = AuthService();

      runApp(SalonBillingApp(
        storageService: storageService,
        authService: authService,
      ));
    }, (error, stack) {
      print('Uncaught zone error: $error');
      print(stack);
    });
  } catch (e, st) {
    // Print error to console and show a simple error UI for debugging
    // (keeps process alive so we can see logs)
    print('Startup error: $e');
    print(st);
    runApp(MaterialApp(
      home: Scaffold(
        body: Center(
          child: Text('Startup error: $e', style: const TextStyle(color: Colors.black)),
        ),
      ),
    ));
  }
}

class SalonBillingApp extends StatelessWidget {
  final StorageService storageService;
  final AuthService authService;

  const SalonBillingApp({
    Key? key,
    required this.storageService,
    required this.authService,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => BillingProvider(storageService),
        ),
        ChangeNotifierProvider(
          create: (_) => AdminProvider(storageService, authService),
        ),
      ],
      child: MaterialApp(
        title: 'Premium Gents Salon',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const BillingScreen(),
      ),
    );
  }
}
