part of 'agenda_bloc.dart';

/// Acciones que la interfaz envía al AgendaBloc.
sealed class AgendaEvent {
  const AgendaEvent();
}

/// Carga inicial (o recarga) de categorías y eventos.
final class AgendaCargada extends AgendaEvent {
  const AgendaCargada();
}

/// El usuario tocó un día en el calendario.
final class DiaSeleccionado extends AgendaEvent {
  final DateTime dia;

  const DiaSeleccionado(this.dia);
}

/// Guardar un evento: lo crea si es nuevo o lo actualiza si ya existe.
final class EventoGuardado extends AgendaEvent {
  final Evento evento;

  const EventoGuardado(this.evento);
}

final class EventoEliminado extends AgendaEvent {
  final int id;

  const EventoEliminado(this.id);
}
