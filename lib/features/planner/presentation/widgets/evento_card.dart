import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/color_utils.dart';
import '../../domain/entities/evento.dart';

/// Tarjeta de un evento: barra de color de la categoría, título, horas
/// y ubicación. Se desliza hacia la izquierda para eliminar.
class EventoCard extends StatelessWidget {
  final Evento evento;
  final VoidCallback onTap;
  final Future<bool> Function() onEliminar;

  const EventoCard({
    super.key,
    required this.evento,
    required this.onTap,
    required this.onEliminar,
  });

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;
    final colorCategoria = colorDesdeHex(evento.categoria?.colorHex);

    return Dismissible(
      key: ValueKey('evento-${evento.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => onEliminar(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          color: colores.error,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(Icons.delete_outline, color: colores.onError),
      ),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 6, color: colorCategoria),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.schedule, size: 16, color: colores.primary),
                            const SizedBox(width: 6),
                            Text(
                              evento.rangoHoras,
                              style: texto.labelLarge?.copyWith(
                                color: colores.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Spacer(),
                            if (evento.categoria != null)
                              _Etiqueta(
                                texto: evento.categoria!.nombre,
                                color: colorCategoria,
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          evento.titulo,
                          style: texto.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (evento.descripcion.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            evento.descripcion,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: texto.bodyMedium?.copyWith(
                              color: colores.onSurfaceVariant,
                            ),
                          ),
                        ],
                        if (evento.ubicacion.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(
                                Icons.place_outlined,
                                size: 16,
                                color: colores.onSurfaceVariant,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  evento.ubicacion,
                                  overflow: TextOverflow.ellipsis,
                                  style: texto.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Etiqueta extends StatelessWidget {
  final String texto;
  final Color color;

  const _Etiqueta({required this.texto, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        texto,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
