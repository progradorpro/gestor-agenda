import '../repositories/agenda_repository.dart';

/// Caso de uso: eliminar un evento por su id.
class EliminarEvento {
  final AgendaRepository _repository;

  const EliminarEvento(this._repository);

  Future<void> call(int id) => _repository.eliminarEvento(id);
}
