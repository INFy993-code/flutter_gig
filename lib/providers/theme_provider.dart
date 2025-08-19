import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// === Основные цвета ===
const darkBackground = Color(0xFF181920);
const darkCard = Color(0xFF23293a);
const darkText = Colors.white;
const darkSubtext = Colors.white54;
const accentBlue = Colors.blueAccent;

const lightBackground = Color(0xFFF8F9FB);
const lightCard = Color(0xFFE8ECF3);
const lightText = Color(0xFF181920);
const lightSubtext = Color(0xFF5E6173);

// === Темы ===
final ThemeData darkTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: darkBackground,
  cardColor: darkCard,
  primaryColor: accentBlue,
  appBarTheme: AppBarTheme(
    backgroundColor: darkBackground,
    foregroundColor: darkText,
    elevation: 0,
    titleTextStyle: TextStyle(
      color: darkText,
      fontWeight: FontWeight.bold,
      fontSize: 22,
    ),
  ),
  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: darkText, fontSize: 17),
    bodyMedium: TextStyle(color: darkSubtext, fontSize: 15),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: accentBlue,
      foregroundColor: Colors.white,
      minimumSize: Size.fromHeight(48),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
      ),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: darkCard,
    labelStyle: TextStyle(color: darkSubtext),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
    ),
  ),
);

final ThemeData lightTheme = ThemeData(
  brightness: Brightness.light,
  scaffoldBackgroundColor: lightBackground,
  cardColor: lightCard,
  primaryColor: accentBlue,
  appBarTheme: AppBarTheme(
    backgroundColor: lightBackground,
    foregroundColor: lightText,
    elevation: 0,
    titleTextStyle: TextStyle(
      color: lightText,
      fontWeight: FontWeight.bold,
      fontSize: 22,
    ),
  ),
  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: lightText, fontSize: 17),
    bodyMedium: TextStyle(color: lightSubtext, fontSize: 15),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: accentBlue,
      foregroundColor: Colors.white,
      minimumSize: Size.fromHeight(48),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
      ),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: lightCard,
    labelStyle: TextStyle(color: lightSubtext),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
    ),
  ),
);

// === Провайдер управления темой ===
class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  ThemeProvider() {
    _loadTheme();
  }

  void setTheme(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('themeMode', mode.toString());
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final str = prefs.getString('themeMode');
    if (str != null) {
      switch (str) {
        case 'ThemeMode.light':
          _themeMode = ThemeMode.light;
          break;
        case 'ThemeMode.dark':
          _themeMode = ThemeMode.dark;
          break;
        default:
          _themeMode = ThemeMode.system;
      }
      notifyListeners();
    }
  }
}
