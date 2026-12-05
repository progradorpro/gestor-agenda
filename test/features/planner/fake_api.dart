import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// API falsa en memoria que imita a la API FastAPI real.
MockClient crearApiFalsa() {
  final categorias = [
    {'id': 1, 'nombre': 'Trabajo', 'color': '#4338CA'},
    {'id': 2, 'nombre': 'Estudio', 'color': '#0EA5E9'},
  ];
  final eventos = <Map<String, dynamic>>[
    {
      'id': 1,
      'titulo': 'Sustentación Flutter',
      'descripcion': 'Taller 3',
      'fecha': '2026-12-10',
      'hora_inicio': '08:00:00',
      'hora_fin': '10:00:00',
      'ubicacion': 'SENA',
      'categoria_id': 2,
      'categoria_nombre': 'Estudio',
      'categoria_color': '#0EA5E9',
    },
  ];
  var siguienteId = 2;

  Map<String, dynamic> completar(Map<String, dynamic> body, int id) {
    final categoria = categorias.firstWhere((c) => c['id'] == body['categoria_id']);
    return {
      ...body,
      'id': id,
      'hora_inicio': '${body['hora_inicio']}:00',
      'hora_fin': body['hora_fin'] == null ? null : '${body['hora_fin']}:00',
      'categoria_nombre': categoria['nombre'],
      'categoria_color': categoria['color'],
    };
  }

  http.Response json(Object? data, [int status = 200]) => http.Response(
        jsonEncode(data),
        status,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );

  return MockClient((request) async {
    final path = request.url.path;
    if (path == '/api/categorias') return json(categorias);
    if (path == '/api/eventos' && request.method == 'GET') return json(eventos);
    if (path == '/api/eventos' && request.method == 'POST') {
      final nuevo = completar(jsonDecode(request.body), siguienteId++);
      eventos.add(nuevo);
      return json(nuevo, 201);
    }
    final id = int.parse(path.split('/').last);
    final indice = eventos.indexWhere((e) => e['id'] == id);
    if (indice == -1) return json({'detail': 'Evento no encontrado'}, 404);
    if (request.method == 'PUT') {
      eventos[indice] = completar(jsonDecode(request.body), id);
      return json(eventos[indice]);
    }
    if (request.method == 'DELETE') {
      eventos.removeAt(indice);
      return http.Response('', 204);
    }
    return json({'detail': 'No soportado'}, 405);
  });
}
