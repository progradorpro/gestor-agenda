import '../entities/evento.dart';
import '../repositories/agenda_repository.dart';

/// Caso de uso: listar eventos (opcionalmente en un rango de fechas),
/// ordenados por fecha y hora de inicio.
class ListarEventos {
  final AgendaRepository _repository;

  const ListarEventos(this._repository);

  Future<List<Evento>> call({DateTime? desde, DateTime? hasta}) async {
    final eventos = await _repository.obtenerEventos(desde: desde, hasta: hasta);
    return [...eventos]
      ..sort((a, b) {
        final porFecha = a.fecha.compareTo(b.fecha);
        return porFecha != 0 ? porFecha : a.horaInicio.compareTo(b.horaInicio);
      });
  }
}
