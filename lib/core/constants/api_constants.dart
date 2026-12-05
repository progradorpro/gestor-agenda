/// URLs y rutas de la API REST (FastAPI desplegada en Vercel).
abstract final class ApiConstants {
  /// URL base de la API. Se cambia sin tocar código al compilar:
  /// `flutter run --dart-define=API_URL=https://mi-api.vercel.app`
  ///
  /// En el emulador de Android, "localhost" del computador es 10.0.2.2.
  static const String _apiUrl = String.fromEnvironment('API_URL');
  static const String baseUrl =
      _apiUrl == '' ? 'http://localhost:8000' : _apiUrl;

  static const String categorias = '/api/categorias';
  static const String eventos = '/api/eventos';
  static String evento(int id) => '/api/eventos/$id';

  static const Duration timeout = Duration(seconds: 15);
}
