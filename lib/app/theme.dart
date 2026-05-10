import 'package:flutter/material.dart';

/// SmartDoz görsel kimliği — ferah arka plan, indigo birincil, turkuaz vurgu.
class AppTheme {
  /// Ana renk: Indigo (#4F46E5)
  static const primaryColor = Color(0xFF4F46E5);

  /// İkincil vurgu: Canlı turkuaz (gradient ve FAB için)
  static const accentTurquoise = Color(0xFF06B6D4);

  static const scaffoldBackground = Color(0xFFF8FAFC);

  static const LinearGradient primaryButtonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[
      primaryColor,
      Color(0xFF6366F1),
      accentTurquoise,
    ],
    stops: [0.0, 0.55, 1.0],
  );

  static const LinearGradient fabGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[
      primaryColor,
      accentTurquoise,
    ],
  );

  /// İsimden kestirilen kategori için kart / avatar pastel tonları (bilgi amaçlı).
  static MedicationAccent accentForMedicationName(String name) {
    final n = name.toLowerCase();
    if (n.contains('vitamin') ||
        n.contains('vit ') ||
        n.contains('d3') ||
        n.contains('b12') ||
        n.contains('folik')) {
      return MedicationAccent.vitamin;
    }
    if (n.contains('aspirin') ||
        n.contains('asetilsalisilik') ||
        n.contains('ibuprofen') ||
        n.contains('naproksen')) {
      return MedicationAccent.nsaid;
    }
    if (n.contains('insülin') || n.contains('insulin')) {
      return MedicationAccent.diabetes;
    }
    return MedicationAccent.general;
  }

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          primary: primaryColor,
          secondary: accentTurquoise,
          surface: Colors.white,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: scaffoldBackground,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: Color(0xFF1E293B),
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 3,
          shadowColor: const Color(0xFF64748B).withValues(alpha: 0.12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide.none,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: primaryColor, width: 2),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 0,
          ),
        ),
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          brightness: Brightness.dark,
        ),
      );
}

/// İlaç listesi avatarları için yumuşak pastel çiftleri.
class MedicationAccent {
  const MedicationAccent._(this.avatarBackground, this.avatarForeground);

  final Color avatarBackground;
  final Color avatarForeground;

  static const vitamin = MedicationAccent._(
    Color(0xFFFFF7D6),
    Color(0xFFB45309),
  );
  static const nsaid = MedicationAccent._(
    Color(0xFFFFE4E9),
    Color(0xFFE11D48),
  );
  static const diabetes = MedicationAccent._(
    Color(0xFFE0F2FE),
    Color(0xFF0284C7),
  );
  static const general = MedicationAccent._(
    Color(0xFFEEF2FF),
    Color(0xFF4F46E5),
  );
}
