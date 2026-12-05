import '../../../../core/errors/failures.dart';
import '../entities/evento.dart';
import '../repositories/agenda_repository.dart';
import 'validar_evento.dart';

/// Caso de uso: actualizar un evento existente.
class ActualizarEvento {
  final AgendaRepository _repository;

  const ActualizarEvento(this._repository);

  Future<Evento> call(Evento evento) {
    if (evento.esNuevo) {
      throw const ValidationFailure('El evento aún no existe');
    }
    validarEvento(evento);
    return _repository.actualizarEvento(
      evento.copyWith(titulo: evento.titulo.trim()),
    );
  }
}
