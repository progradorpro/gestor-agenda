import '../models/categoria_model.dart';
import '../models/evento_model.dart';

/// Fuente local (caché en memoria). Guarda la última respuesta correcta
/// de la API para seguir mostrando datos si se pierde la conexión.
class AgendaLocalDataSource {
  List<CategoriaModel>? _categorias;
  List<EventoModel>? _eventos;

  List<CategoriaModel>? get categorias => _categorias;
  List<EventoModel>? get eventos => _eventos;

  void guardarCategorias(List<CategoriaModel> categorias) =>
      _categorias = List.unmodifiable(categorias);

  void guardarEventos(List<EventoModel> eventos) =>
      _eventos = List.unmodifiable(eventos);

  void limpiar() {
    _categorias = null;
    _eventos = null;
  }
}
