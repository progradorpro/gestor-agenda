import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/color_utils.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/evento.dart';

/// Calendario mensual interactivo (hecho a mano, sin librerías externas).
/// Marca con puntos de color los días que tienen eventos y avisa qué día
/// tocó el usuario.
class CalendarioAgenda extends StatefulWidget {
  final List<Evento> eventos;
  final DateTime diaSeleccionado;
  final ValueChanged<DateTime> onDiaSeleccionado;

  const CalendarioAgenda({
    super.key,
    required this.eventos,
    required this.diaSeleccionado,
    required this.onDiaSeleccionado,
  });

  @override
  State<CalendarioAgenda> createState() => _CalendarioAgendaState();
}

class _CalendarioAgendaState extends State<CalendarioAgenda> {
  static const _diasSemana = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

  late DateTime _mesVisible = _primerDiaDelMes(widget.diaSeleccionado);

  static DateTime _primerDiaDelMes(DateTime fecha) =>
      DateTime(fecha.year, fecha.month);

  @override
  void didUpdateWidget(CalendarioAgenda oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Si el día seleccionado cambia de mes (ej. botón "Hoy"), lo mostramos.
    final mesNuevo = _primerDiaDelMes(widget.diaSeleccionado);
    if (!DateFormatter.mismoDia(
          _primerDiaDelMes(oldWidget.diaSeleccionado),
          mesNuevo,
        )) {
      _mesVisible = mesNuevo;
    }
  }

  void _cambiarMes(int delta) => setState(() {
        _mesVisible = DateTime(_mesVisible.year, _mesVisible.month + delta);
      });

  /// Agrupa los eventos por día para pintar los puntos rápidamente.
  Map<DateTime, List<Evento>> _eventosPorDia() {
    final mapa = <DateTime, List<Evento>>{};
    for (final evento in widget.eventos) {
      mapa.putIfAbsent(DateFormatter.soloFecha(evento.fecha), () => []).add(evento);
    }
    return mapa;
  }

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;
    final eventosPorDia = _eventosPorDia();

    // Lunes = 1 ... Domingo = 7. Celdas vacías antes del día 1.
    final espaciosIniciales = _mesVisible.weekday - 1;
    final diasDelMes = DateTime(_mesVisible.year, _mesVisible.month + 1, 0).day;
    final totalCeldas = ((espaciosIniciales + diasDelMes) / 7).ceil() * 7;

    final semanas = <Widget>[];
    for (var inicio = 0; inicio < totalCeldas; inicio += 7) {
      semanas.add(Row(
        children: [
          for (var celda = inicio; celda < inicio + 7; celda++)
            Expanded(
              child: _construirDia(
                celda - espaciosIniciales + 1,
                diasDelMes,
                eventosPorDia,
              ),
            ),
        ],
      ));
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Mes anterior',
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => _cambiarMes(-1),
                ),
                Expanded(
                  child: Text(
                    DateFormatter.mesAnio(_mesVisible),
                    textAlign: TextAlign.center,
                    style: texto.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  tooltip: 'Mes siguiente',
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => _cambiarMes(1),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                for (final dia in _diasSemana)
                  Expanded(
                    child: Center(
                      child: Text(
                        dia,
                        style: texto.labelMedium?.copyWith(
                          color: colores.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            ...semanas,
          ],
        ),
      ),
    );
  }

  Widget _construirDia(
    int numeroDia,
    int diasDelMes,
    Map<DateTime, List<Evento>> eventosPorDia,
  ) {
    if (numeroDia < 1 || numeroDia > diasDelMes) {
      return const SizedBox(height: 46);
    }

    final colores = Theme.of(context).colorScheme;
    final fecha = DateTime(_mesVisible.year, _mesVisible.month, numeroDia);
    final seleccionado = DateFormatter.mismoDia(fecha, widget.diaSeleccionado);
    final esHoy = DateFormatter.mismoDia(fecha, DateTime.now());
    final eventosDelDia = eventosPorDia[fecha] ?? const <Evento>[];

    return SizedBox(
      height: 46,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => widget.onDiaSeleccionado(fecha),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: seleccionado
                    ? colores.primary
                    : esHoy
                        ? colores.primary.withValues(alpha: 0.15)
                        : null,
              ),
              child: Text(
                '$numeroDia',
                style: TextStyle(
                  color: seleccionado
                      ? colores.onPrimary
                      : esHoy
                          ? colores.primary
                          : colores.onSurface,
                  fontWeight:
                      seleccionado || esHoy ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
            const SizedBox(height: 2),
            SizedBox(
              height: 6,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final evento in eventosDelDia.take(3))
                    Container(
                      width: 5,
                      height: 5,
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colorDesdeHex(evento.categoria?.colorHex),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
