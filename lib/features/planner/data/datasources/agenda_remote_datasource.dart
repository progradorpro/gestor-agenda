import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/date_formatter.dart';
import '../models/categoria_model.dart';
import '../models/evento_model.dart';

/// Fuente remota: la API REST (FastAPI en Vercel) conectada a Neon.
abstract interface class AgendaRemoteDataSource {
  Future<List<CategoriaModel>> obtenerCategorias();
  Future<List<EventoModel>> obtenerEventos({DateTime? desde, DateTime? hasta});
  Future<EventoModel> crearEvento(EventoModel evento);
  Future<EventoModel> actualizarEvento(EventoModel evento);
  Future<void> eliminarEvento(int id);
}

class AgendaRemoteDataSourceImpl implements AgendaRemoteDataSource {
  final ApiClient _api;

  const AgendaRemoteDataSourceImpl(this._api);

  @override
  Future<List<CategoriaModel>> obtenerCategorias() async {
    final json = await _api.get(ApiConstants.categorias) as List<dynamic>;
    return json
        .map((e) => CategoriaModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<EventoModel>> obtenerEventos({
    DateTime? desde,
    DateTime? hasta,
  }) async {
    final json = await _api.get(
      ApiConstants.eventos,
      query: {
        if (desde != null) 'desde': DateFormatter.toApi(desde),
        if (hasta != null) 'hasta': DateFormatter.toApi(hasta),
      },
    ) as List<dynamic>;
    return json
        .map((e) => EventoModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<EventoModel> crearEvento(EventoModel evento) async {
    final json = await _api.post(ApiConstants.eventos, evento.toJson());
    return EventoModel.fromJson(json as Map<String, dynamic>);
  }

  @override
  Future<EventoModel> actualizarEvento(EventoModel evento) async {
    final json = await _api.put(ApiConstants.evento(evento.id!), evento.toJson());
    return EventoModel.fromJson(json as Map<String, dynamic>);
  }

  @override
  Future<void> eliminarEvento(int id) => _api.delete(ApiConstants.evento(id));
}
