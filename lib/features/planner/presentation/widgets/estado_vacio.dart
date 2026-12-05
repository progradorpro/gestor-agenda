import 'package:material_ui/material_ui.dart';

/// Mensaje con ícono para listas vacías o errores.
class EstadoVacio extends StatelessWidget {
  final IconData icon;
  final String titulo;
  final String? mensaje;
  final Widget? accion;

  const EstadoVacio({
    super.key,
    required this.icon,
    required this.titulo,
    this.mensaje,
    this.accion,
  });

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: colores.outline),
          const SizedBox(height: 12),
          Text(
            titulo,
            textAlign: TextAlign.center,
            style: texto.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          if (mensaje != null) ...[
            const SizedBox(height: 4),
            Text(
              mensaje!,
              textAlign: TextAlign.center,
              style: texto.bodyMedium?.copyWith(color: colores.onSurfaceVariant),
            ),
          ],
          if (accion != null) ...[const SizedBox(height: 16), accion!],
        ],
      ),
    );
  }
}
