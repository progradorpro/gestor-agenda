import 'package:material_ui/material_ui.dart';

/// Tema visual (ThemeData) del Gestor de Agenda, en modo claro y oscuro.
abstract final class AppTheme {
  static const Color primario = Color(0xFF0F766E); // verde azulado
  static const Color acento = Color(0xFFF59E0B);

  static ThemeData get claro => _construir(Brightness.light);
  static ThemeData get oscuro => _construir(Brightness.dark);

  static ThemeData _construir(Brightness brillo) {
    final esClaro = brillo == Brightness.light;
    final colores = ColorScheme.fromSeed(
      seedColor: primario,
      brightness: brillo,
      primary: esClaro ? primario : null,
      tertiary: acento,
    );

    final bordeRedondeado = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: colores.outlineVariant),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colores,
      scaffoldBackgroundColor:
          esClaro ? const Color(0xFFF4F7F6) : colores.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: esClaro ? primario : colores.surface,
        foregroundColor: esClaro ? Colors.white : colores.onSurface,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: esClaro ? Colors.white : colores.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: esClaro ? Colors.white : colores.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colores.outlineVariant.withValues(alpha: 0.6)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: esClaro ? Colors.white : colores.surfaceContainerHigh,
        border: bordeRedondeado,
        enabledBorder: bordeRedondeado,
        focusedBorder: bordeRedondeado.copyWith(
          borderSide: BorderSide(color: colores.primary, width: 2),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colores.primary,
        foregroundColor: colores.onPrimary,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
