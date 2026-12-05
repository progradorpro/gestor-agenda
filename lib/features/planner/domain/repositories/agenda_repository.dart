import '../entities/categoria.dart';
import '../entities/evento.dart';

/// Contrato de la agenda. La capa de datos lo implementa (API + Neon).
/// Si algo sale mal, los métodos lanzan un Failure.
abstract interface class AgendaRepository {
  Future<List<Categoria>> obtenerCategorias();

  Future<List<Evento>> obtenerEventos({DateTime? desde, DateTime? hasta});

  Future<Evento> crearEvento(Evento evento);

  Future<Evento> actualizarEvento(Evento evento);

  Future<void> eliminarEvento(int id);
}
