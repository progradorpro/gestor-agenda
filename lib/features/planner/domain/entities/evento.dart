import 'package:equatable/equatable.dart';

import 'categoria.dart';
import 'hora.dart';

/// Evento de la agenda (objeto de negocio puro).
class Evento extends Equatable {
  /// null mientras el evento no se ha guardado en la base de datos.
  final int? id;
  final String titulo;
  final String descripcion;
  final DateTime fecha;
  final Hora horaInicio;
  final Hora? horaFin;
  final String ubicacion;
  final int categoriaId;

  /// Datos de la categoría (llegan de la API al consultar).
  final Categoria? categoria;

  const Evento({
    this.id,
    required this.titulo,
    this.descripcion = '',
    required this.fecha,
    required this.horaInicio,
    this.horaFin,
    this.ubicacion = '',
    required this.categoriaId,
    this.categoria,
  });

  bool get esNuevo => id == null;

  /// "08:00 - 10:00" o solo "08:00" si no tiene hora de fin.
  String get rangoHoras =>
      horaFin == null ? horaInicio.formato : '${horaInicio.formato} - ${horaFin!.formato}';

  Evento copyWith({
    int? id,
    String? titulo,
    String? descripcion,
    DateTime? fecha,
    Hora? horaInicio,
    Hora? horaFin,
    bool quitarHoraFin = false,
    String? ubicacion,
    int? categoriaId,
    Categoria? categoria,
  }) {
    return Evento(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      descripcion: descripcion ?? this.descripcion,
      fecha: fecha ?? this.fecha,
      horaInicio: horaInicio ?? this.horaInicio,
      horaFin: quitarHoraFin ? null : (horaFin ?? this.horaFin),
      ubicacion: ubicacion ?? this.ubicacion,
      categoriaId: categoriaId ?? this.categoriaId,
      categoria: categoria ?? this.categoria,
    );
  }

  @override
  List<Object?> get props => [
        id,
        titulo,
        descripcion,
        fecha,
        horaInicio,
        horaFin,
        ubicacion,
        categoriaId,
        categoria,
      ];
}
