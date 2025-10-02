import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// Importamos Hive, necesario para DbHelper.init()
import 'package:hive_flutter/hive_flutter.dart'; 
import 'database/db_helper.dart'; // Importa tu helper de base de datos
import 'providers/theme_provider.dart';
// Asegúrate de que importas el LoginScreen
import 'screens/login_screen.dart'; 
// import 'screens/home_screen.dart'; // Ya no es el destino principal

void main() async {
  // Asegura que Flutter esté inicializado antes de llamar a servicios nativos (como Hive)
  WidgetsFlutterBinding.ensureInitialized();
  
  // 1. Inicializa Hive globalmente
  await Hive.initFlutter();
  
  // 2. Inicializa la base de datos específica (asumiendo que DbHelper.init() usa Hive)
  await DbHelper.init();
  
  // 3. Ejecuta la aplicación, envolviéndola en el Provider
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Usamos Consumer para que MaterialApp escuche los cambios de tema del Provider
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        // Usamos el color base del provider
        final Color currentThemeColor = themeProvider.currentTheme;

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Guía Turística',
          
          // Configuramos el tema base
          theme: ThemeData(
            // El esquema de color es crucial para que los widgets reaccionen bien
            colorScheme: ColorScheme.light(
              primary: Colors.deepPurple, // Color principal (botones, iconos)
              secondary: Colors.blueAccent,
              background: currentThemeColor, // Color de fondo del Scaffold
            ),
            
            // El color de fondo del Scaffold viene del ColorScheme.background
            scaffoldBackgroundColor: currentThemeColor, 
            
            // Estilo del AppBar, asegurando buen contraste
            appBarTheme: AppBarTheme(
              backgroundColor: currentThemeColor,
              elevation: 1,
              titleTextStyle: const TextStyle(
                color: Colors.black87,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              iconTheme: const IconThemeData(color: Colors.black87),
            ),
            
            // Definición explícita para el FAB, usando el primario para mayor visibilidad
            floatingActionButtonTheme: const FloatingActionButtonThemeData(
              backgroundColor: Colors.deepPurple, 
              foregroundColor: Colors.white,
            ),
            
            useMaterial3: true,
          ),
          
          // Definimos la pantalla de inicio como LoginScreen
          home: const LoginScreen(), 
        );
      },
    );
  }
}
