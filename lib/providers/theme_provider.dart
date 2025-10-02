import 'package:flutter/material.dart';

// Lista de colores para elegir
final List<Color> themeColors = [
  const Color(0xFFFBEFFF), // Lila muy claro (Tu color original)
  const Color(0xFFE3F2FD), // Un azul claro
  const Color(0xFFE8F5E9), // Un verde menta
  const Color(0xFFFFF3E0), // Un naranja suave
];

class ThemeProvider extends ChangeNotifier {
  int _currentColorIndex = 0;
  
  // El color inicial es el primero de la lista
  Color _currentTheme = themeColors[0];

  Color get currentTheme => _currentTheme;

  // Función para cambiar al siguiente color de la lista
  void changeTheme() {
    _currentColorIndex = (_currentColorIndex + 1) % themeColors.length;
    _currentTheme = themeColors[_currentColorIndex];
    notifyListeners(); // Notifica a los widgets para que se redibujen
  }
}
