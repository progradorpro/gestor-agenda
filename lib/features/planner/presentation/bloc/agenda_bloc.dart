import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/categoria.dart';
import '../../domain/entities/evento.dart';
import '../../domain/usecases/actualizar_evento.dart';
import '../../domain/usecases/crear_evento.dart';
import '../../domain/usecases/eliminar_evento.dart';
import '../../domain/usecases/listar_eventos.dart';
import '../../domain/usecases/obtener_categorias.dart';

part 'agenda_event.dart';
part 'agenda_state.dart';

/// BLoC de la agenda: conecta la interfaz con los casos de uso.
class AgendaBloc extends Bloc<AgendaEvent, AgendaState> {
  final ListarEventos _listarEventos;
  final ObtenerCategorias _obtenerCategorias;
  final CrearEvento _crearEvento;
  final ActualizarEvento _actualizarEvento;
  final EliminarEvento _eliminarEvento;

  int _contadorAvisos = 0;

  AgendaBloc(
    this._listarEventos,
    this._obtenerCategorias,
    this._crearEvento,
    this._actualizarEvento,
    this._eliminarEvento, {
    DateTime? hoy,
  }) : super(
          AgendaState(
            diaSeleccionado: DateFormatter.soloFecha(hoy ?? DateTime.now()),
          ),
        ) {
    on<AgendaCargada>(_onCargada);
    on<DiaSeleccionado>(_onDiaSeleccionado);
    on<EventoGuardado>(_onGuardado);
    on<EventoEliminado>(_onEliminado);
  }

  AgendaAviso _aviso(String texto, TipoOperacion tipo) =>
      AgendaAviso(++_contadorAvisos, texto, tipo);

  Future<void> _onCargada(AgendaCargada event, Emitter<AgendaState> emit) async {
    emit(state.copyWith(status: AgendaStatus.cargando));
    try {
      final resultados = await Future.wait([
        _obtenerCategorias(),
        _listarEventos(),
      ]);
      emit(state.copyWith(
        status: AgendaStatus.listo,
        categorias: resultados[0] as List<Categoria>,
        eventos: resultados[1] as List<Evento>,
      ));
    } on Failure catch (f) {
      emit(state.copyWith(status: AgendaStatus.error, error: f.message));
    }
  }

  void _onDiaSeleccionado(DiaSeleccionado event, Emitter<AgendaState> emit) {
    emit(state.copyWith(diaSeleccionado: DateFormatter.soloFecha(event.dia)));
  }

  Future<void> _onGuardado(EventoGuardado event, Emitter<AgendaState> emit) async {
    emit(state.copyWith(guardando: true));
    final esNuevo = event.evento.esNuevo;
    try {
      final guardado = esNuevo
          ? await _crearEvento(event.evento)
          : await _actualizarEvento(event.evento);

      final eventos = [
        for (final e in state.eventos)
          if (e.id != guardado.id) e,
        guardado,
      ]..sort((a, b) {
          final porFecha = a.fecha.compareTo(b.fecha);
          return porFecha != 0 ? porFecha : a.horaInicio.compareTo(b.horaInicio);
        });

      emit(state.copyWith(
        guardando: false,
        eventos: eventos,
        diaSeleccionado: DateFormatter.soloFecha(guardado.fecha),
        aviso: esNuevo
            ? _aviso('Evento creado', TipoOperacion.creado)
            : _aviso('Evento actualizado', TipoOperacion.actualizado),
      ));
    } on Failure catch (f) {
      emit(state.copyWith(
        guardando: false,
        aviso: _aviso(f.message, TipoOperacion.fallido),
      ));
    }
  }

  Future<void> _onEliminado(EventoEliminado event, Emitter<AgendaState> emit) async {
    emit(state.copyWith(guardando: true));
    try {
      await _eliminarEvento(event.id);
      emit(state.copyWith(
        guardando: false,
        eventos: state.eventos.where((e) => e.id != event.id).toList(),
        aviso: _aviso('Evento eliminado', TipoOperacion.eliminado),
      ));
    } on Failure catch (f) {
      emit(state.copyWith(
        guardando: false,
        aviso: _aviso(f.message, TipoOperacion.fallido),
      ));
    }
  }
}
