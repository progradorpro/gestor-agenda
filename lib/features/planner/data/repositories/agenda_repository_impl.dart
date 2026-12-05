import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/categoria.dart';
import '../../domain/entities/evento.dart';
import '../../domain/repositories/agenda_repository.dart';
import '../datasources/agenda_local_datasource.dart';
import '../datasources/agenda_remote_datasource.dart';
import '../models/evento_model.dart';

/// Implementación del contrato: consulta la API y usa la caché local
/// como respaldo cuando no hay conexión.
class AgendaRepositoryImpl implements AgendaRepository {
  final AgendaRemoteDataSource _remote;
  final AgendaLocalDataSource _local;

  const AgendaRepositoryImpl(this._remote, this._local);

  @override
  Future<List<Categoria>> obtenerCategorias() => _ejecutar(() async {
        try {
          final categorias = await _remote.obtenerCategorias();
          _local.guardarCategorias(categorias);
          return categorias;
        } on NetworkException {
          final cache = _local.categorias;
          if (cache != null) return cache;
          rethrow;
        }
      });

  @override
  Future<List<Evento>> obtenerEventos({DateTime? desde, DateTime? hasta}) =>
      _ejecutar(() async {
        try {
          final eventos = await _remote.obtenerEventos(desde: desde, hasta: hasta);
          if (desde == null && hasta == null) _local.guardarEventos(eventos);
          return eventos;
        } on NetworkException {
          final cache = _local.eventos;
          if (cache != null && desde == null && hasta == null) return cache;
          rethrow;
        }
      });

  @override
  Future<Evento> crearEvento(Evento evento) =>
      _ejecutar(() => _remote.crearEvento(EventoModel.fromEntity(evento)));

  @override
  Future<Evento> actualizarEvento(Evento evento) =>
      _ejecutar(() => _remote.actualizarEvento(EventoModel.fromEntity(evento)));

  @override
  Future<void> eliminarEvento(int id) =>
      _ejecutar(() => _remote.eliminarEvento(id));

  /// Convierte las excepciones técnicas en Failures del dominio.
  Future<T> _ejecutar<T>(Future<T> Function() accion) async {
    try {
      return await accion();
    } on ServerException catch (e) {
      throw ServerFailure(e.message);
    } on NetworkException catch (e) {
      throw NetworkFailure(e.message);
    } on FormatException {
      throw const ServerFailure('La respuesta del servidor no es válida');
    }
  }
}
