import '../entities/evento.dart';
import '../repositories/agenda_repository.dart';
import 'validar_evento.dart';

/// Caso de uso: crear un evento nuevo.
class CrearEvento {
  final AgendaRepository _repository;

  const CrearEvento(this._repository);

  Future<Evento> call(Evento evento) {
    validarEvento(evento);
    return _repository.crearEvento(evento.copyWith(titulo: evento.titulo.trim()));
  }
}
