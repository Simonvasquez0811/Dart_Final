import 'package:flutter/material.dart';
import 'database/db_helper.dart';
import 'screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DbHelper.init(); // ✅ inicializa Hive
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Guía Turística',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const LoginScreen(), // ✅ aquí empieza tu app
    );
  }
}
