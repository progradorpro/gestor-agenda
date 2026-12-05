part of 'agenda_bloc.dart';

enum AgendaStatus { inicial, cargando, listo, error }

enum TipoOperacion { creado, actualizado, eliminado, fallido }

/// Mensaje de una sola vez (SnackBar). El [id] distingue dos avisos
/// con el mismo texto para que el listener los muestre ambos.
class AgendaAviso extends Equatable {
  final int id;
  final String texto;
  final TipoOperacion tipo;

  const AgendaAviso(this.id, this.texto, this.tipo);

  bool get esError => tipo == TipoOperacion.fallido;

  @override
  List<Object?> get props => [id, texto, tipo];
}

class AgendaState extends Equatable {
  final AgendaStatus status;
  final List<Evento> eventos;
  final List<Categoria> categorias;
  final DateTime diaSeleccionado;
  final bool guardando;
  final String? error;
  final AgendaAviso? aviso;

  const AgendaState({
    this.status = AgendaStatus.inicial,
    this.eventos = const [],
    this.categorias = const [],
    required this.diaSeleccionado,
    this.guardando = false,
    this.error,
    this.aviso,
  });

  /// Eventos del día seleccionado, ya ordenados por hora.
  List<Evento> get eventosDelDia => eventos
      .where((e) => DateFormatter.mismoDia(e.fecha, diaSeleccionado))
      .toList();

  AgendaState copyWith({
    AgendaStatus? status,
    List<Evento>? eventos,
    List<Categoria>? categorias,
    DateTime? diaSeleccionado,
    bool? guardando,
    String? error,
    AgendaAviso? aviso,
  }) {
    return AgendaState(
      status: status ?? this.status,
      eventos: eventos ?? this.eventos,
      categorias: categorias ?? this.categorias,
      diaSeleccionado: diaSeleccionado ?? this.diaSeleccionado,
      guardando: guardando ?? this.guardando,
      error: error ?? this.error,
      aviso: aviso ?? this.aviso,
    );
  }

  @override
  List<Object?> get props => [
        status,
        eventos,
        categorias,
        diaSeleccionado,
        guardando,
        error,
        aviso,
      ];
}
