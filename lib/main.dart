import 'package:flutter/material.dart';
import 'package:pokemon_app/screens/home/home_screen.dart'; // Importa tu nueva pantalla
import 'package:pokemon_app/utils/app_theme.dart'; // Importa tu tema

void main() {
  // Asegura que Flutter Widgets se inicialicen antes de correr la app
  WidgetsFlutterBinding.ensureInitialized(); 
  
  // Ejecuta nuestra app principal
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Quita el banner de Debug en la esquina superior derecha
      debugShowCheckedModeBanner: false, 
      
      // Aplicamos nuestro tema definido, ¡consistencia de diseño!
      theme: AppTheme.lightTheme(), 
      
      // Título que aparece en el selector de aplicaciones
      title: 'Mi App Creativa',
      
      // Definimos la pantalla de inicio
      home: const HomeScreen(),
      
      // Opcional: Definimos rutas nombradas para la navegación futura
      // initialRoute: '/',
      // routes: {
      //   '/': (context) => const HomeScreen(),
      //   // '/settings': (context) => const SettingsScreen(),
      // },
    );
  }
}