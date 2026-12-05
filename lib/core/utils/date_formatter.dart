import 'package:intl/intl.dart';

/// Formatos de fecha en español usados en la interfaz y en la API.
abstract final class DateFormatter {
  static const String locale = 'es_CO';

  /// 2026-12-10 (formato que espera la API).
  static String toApi(DateTime date) => DateFormat('yyyy-MM-dd').format(date);

  /// "miércoles, 10 de diciembre"
  static String largo(DateTime date) =>
      _capitalizar(DateFormat("EEEE, d 'de' MMMM", locale).format(date));

  /// "Diciembre 2026"
  static String mesAnio(DateTime date) =>
      _capitalizar(DateFormat('MMMM y', locale).format(date));

  /// "10 dic 2026"
  static String corto(DateTime date) =>
      DateFormat('d MMM y', locale).format(date);

  /// Quita la hora para comparar solo días.
  static DateTime soloFecha(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static bool mismoDia(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String _capitalizar(String texto) =>
      texto.isEmpty ? texto : texto[0].toUpperCase() + texto.substring(1);
}
