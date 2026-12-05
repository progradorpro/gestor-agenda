import '../../domain/entities/categoria.dart';

/// Mapeo JSON <-> entidad Categoria.
class CategoriaModel extends Categoria {
  const CategoriaModel({
    required super.id,
    required super.nombre,
    required super.colorHex,
  });

  factory CategoriaModel.fromJson(Map<String, dynamic> json) => CategoriaModel(
        id: json['id'] as int,
        nombre: json['nombre'] as String,
        colorHex: json['color'] as String,
      );

  Map<String, dynamic> toJson() => {'id': id, 'nombre': nombre, 'color': colorHex};
}
