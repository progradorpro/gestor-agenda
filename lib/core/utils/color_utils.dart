import 'package:material_ui/material_ui.dart';

/// Convierte "#RRGGBB" en un Color. Si el texto no es válido usa gris.
Color colorDesdeHex(String? hex) {
  final limpio = (hex ?? '').replaceFirst('#', '');
  final valor = int.tryParse(limpio, radix: 16);
  if (limpio.length != 6 || valor == null) return Colors.blueGrey;
  return Color(0xFF000000 | valor);
}
