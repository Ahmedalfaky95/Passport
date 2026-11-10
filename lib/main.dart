import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/api_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final session = await ApiService.instance.currentSession();
  runApp(PassportApp(loggedIn: session != null));
}

class PassportApp extends StatelessWidget {
  const PassportApp({super.key, this.loggedIn = false});

  final bool loggedIn;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Passport',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color.fromARGB(255, 24, 129, 228),
        appBarTheme: const AppBarTheme(centerTitle: true),
      ),
      home: loggedIn ? const HomeScreen() : const LoginScreen(),
    );
  }
}
