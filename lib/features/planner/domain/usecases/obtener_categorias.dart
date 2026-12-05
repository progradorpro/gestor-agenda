import '../entities/categoria.dart';
import '../repositories/agenda_repository.dart';

/// Caso de uso: obtener las categorías disponibles.
class ObtenerCategorias {
  final AgendaRepository _repository;

  const ObtenerCategorias(this._repository);

  Future<List<Categoria>> call() => _repository.obtenerCategorias();
}
