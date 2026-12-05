import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/color_utils.dart';
import '../../domain/entities/categoria.dart';

/// Chips para escoger la categoría de un evento.
class CategoriaSelector extends StatelessWidget {
  final List<Categoria> categorias;
  final int? seleccionada;
  final ValueChanged<int> onChanged;

  const CategoriaSelector({
    super.key,
    required this.categorias,
    required this.seleccionada,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (categorias.isEmpty) {
      return const Text('No se pudieron cargar las categorías');
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final categoria in categorias)
          ChoiceChip(
            avatar: CircleAvatar(
              radius: 6,
              backgroundColor: colorDesdeHex(categoria.colorHex),
            ),
            label: Text(categoria.nombre),
            selected: categoria.id == seleccionada,
            onSelected: (_) => onChanged(categoria.id),
          ),
      ],
    );
  }
}
