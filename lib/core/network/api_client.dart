import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';
import '../errors/exceptions.dart';

/// Cliente HTTP de la app: arma las URLs, envía/recibe JSON y traduce
/// los errores a [ServerException] o [NetworkException].
class ApiClient {
  final http.Client _client;
  final String baseUrl;

  ApiClient(this._client, {this.baseUrl = ApiConstants.baseUrl});

  static const _headers = {'Content-Type': 'application/json'};

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('$baseUrl$path').replace(queryParameters: query);

  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _send(() => _client.get(_uri(path, query), headers: _headers));

  Future<dynamic> post(String path, Map<String, dynamic> body) => _send(
        () => _client.post(_uri(path), headers: _headers, body: jsonEncode(body)),
      );

  Future<dynamic> put(String path, Map<String, dynamic> body) => _send(
        () => _client.put(_uri(path), headers: _headers, body: jsonEncode(body)),
      );

  Future<void> delete(String path) =>
      _send(() => _client.delete(_uri(path), headers: _headers));

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    final http.Response response;
    try {
      response = await request().timeout(ApiConstants.timeout);
    } on TimeoutException {
      throw const NetworkException('El servidor tardó demasiado en responder');
    } on http.ClientException {
      throw const NetworkException();
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(utf8.decode(response.bodyBytes));
    }
    throw ServerException(
      _errorMessage(response),
      statusCode: response.statusCode,
    );
  }

  /// FastAPI devuelve {"detail": "..."} o, en validaciones, una lista.
  String _errorMessage(http.Response response) {
    try {
      final detail = jsonDecode(utf8.decode(response.bodyBytes))['detail'];
      if (detail is String) return detail;
      if (detail is List && detail.isNotEmpty) {
        final msg = detail.first['msg'] as String;
        return msg.replaceFirst('Value error, ', '');
      }
    } catch (_) {
      // Respuesta que no es JSON: se usa el mensaje genérico.
    }
    return 'Error del servidor (${response.statusCode})';
  }
}
