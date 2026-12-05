import 'package:material_ui/material_ui.dart';

/// Botón con aspecto de campo para abrir selectores de fecha u hora.
class SelectorTile extends StatelessWidget {
  final String label;
  final String valor;
  final IconData icon;
  final VoidCallback onTap;
  final VoidCallback? onLimpiar;

  const SelectorTile({
    super.key,
    required this.label,
    required this.valor,
    required this.icon,
    required this.onTap,
    this.onLimpiar,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          suffixIcon: onLimpiar == null
              ? null
              : IconButton(
                  tooltip: 'Quitar',
                  icon: const Icon(Icons.close),
                  onPressed: onLimpiar,
                ),
        ),
        child: Text(valor, style: Theme.of(context).textTheme.bodyLarge),
      ),
    );
  }
}
