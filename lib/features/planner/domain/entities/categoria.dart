import 'package:equatable/equatable.dart';

/// Categoría para clasificar los eventos (Trabajo, Estudio, Personal...).
class Categoria extends Equatable {
  final int id;
  final String nombre;

  /// Color en formato "#RRGGBB".
  final String colorHex;

  const Categoria({
    required this.id,
    required this.nombre,
    required this.colorHex,
  });

  @override
  List<Object?> get props => [id, nombre, colorHex];
}
