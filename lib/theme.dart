import 'package:material_ui/material_ui.dart';

/// Colour palette. Every text/background pair below is >= 4.5:1 on white
/// (WCAG 2.1 AA). White text on green/blue/red/amber is also >= 4.5:1.
class C {
  static const ink = Color(0xFF1A1A1A); // 17:1 on white
  static const grey = Color(0xFF555555); // 7.4:1 on white
  static const line = Color(0xFF8A8A8A); // borders
  static const tint = Color(0xFFE8F5E9);
  static const green = Color(0xFF2E7D32); // Save / Edit / Ready / primary
  static const blue = Color(0xFF1565C0); // Add Product / Processing
  static const red = Color(0xFFC62828); // New / Delete / Out of stock
  static const amber = Color(0xFF9A5B00); // Low stock
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: C.green).copyWith(
      primary: C.green,
      onPrimary: Colors.white,
    ),
  );
  const radius = BorderRadius.all(Radius.circular(12));
  return base.copyWith(
    scaffoldBackgroundColor: Colors.white,
    // Minimum text size in the whole app is 16 sp (Phase 3, Problem 2).
    textTheme: base.textTheme.apply(bodyColor: C.ink, displayColor: C.ink).copyWith(
          headlineSmall: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: C.ink),
          titleLarge: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: C.ink),
          titleMedium: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: C.ink),
          bodyLarge: const TextStyle(fontSize: 18, color: C.ink),
          bodyMedium: const TextStyle(fontSize: 18, color: C.ink),
          bodySmall: const TextStyle(fontSize: 16, color: C.grey),
          labelLarge: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: C.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: C.ink),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      contentPadding: EdgeInsets.all(16),
      hintStyle: TextStyle(fontSize: 18, color: C.grey),
      border: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: C.line, width: 1.5)),
      enabledBorder: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: C.line, width: 1.5)),
      focusedBorder: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: C.green, width: 3)),
      errorStyle: TextStyle(fontSize: 16, color: C.red),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 80,
      backgroundColor: Colors.white,
      indicatorColor: const Color(0xFFC8E6C9),
      labelTextStyle: const WidgetStatePropertyAll(
        TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: C.ink),
      ),
    ),
  );
}
