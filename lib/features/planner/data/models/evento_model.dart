import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/categoria.dart';
import '../../domain/entities/evento.dart';
import '../../domain/entities/hora.dart';

/// Mapeo JSON <-> entidad Evento.
class EventoModel extends Evento {
  const EventoModel({
    super.id,
    required super.titulo,
    super.descripcion,
    required super.fecha,
    required super.horaInicio,
    super.horaFin,
    super.ubicacion,
    required super.categoriaId,
    super.categoria,
  });

  factory EventoModel.fromEntity(Evento e) => EventoModel(
        id: e.id,
        titulo: e.titulo,
        descripcion: e.descripcion,
        fecha: e.fecha,
        horaInicio: e.horaInicio,
        horaFin: e.horaFin,
        ubicacion: e.ubicacion,
        categoriaId: e.categoriaId,
        categoria: e.categoria,
      );

  factory EventoModel.fromJson(Map<String, dynamic> json) {
    final horaFin = json['hora_fin'] as String?;
    return EventoModel(
      id: json['id'] as int?,
      titulo: json['titulo'] as String,
      descripcion: (json['descripcion'] as String?) ?? '',
      fecha: DateTime.parse(json['fecha'] as String),
      horaInicio: Hora.parse(json['hora_inicio'] as String),
      horaFin: horaFin == null ? null : Hora.parse(horaFin),
      ubicacion: (json['ubicacion'] as String?) ?? '',
      categoriaId: json['categoria_id'] as int,
      categoria: json['categoria_nombre'] == null
          ? null
          : Categoria(
              id: json['categoria_id'] as int,
              nombre: json['categoria_nombre'] as String,
              colorHex: json['categoria_color'] as String,
            ),
    );
  }

  /// Cuerpo que se envía a la API en POST y PUT.
  Map<String, dynamic> toJson() => {
        'titulo': titulo,
        'descripcion': descripcion,
        'fecha': DateFormatter.toApi(fecha),
        'hora_inicio': horaInicio.formato,
        'hora_fin': horaFin?.formato,
        'ubicacion': ubicacion,
        'categoria_id': categoriaId,
      };
}
