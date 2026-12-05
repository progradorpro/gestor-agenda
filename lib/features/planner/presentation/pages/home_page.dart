import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/evento.dart';
import '../bloc/agenda_bloc.dart';
import '../widgets/calendario_agenda.dart';
import '../widgets/estado_vacio.dart';
import '../widgets/evento_card.dart';
import 'form_page.dart';

/// Pantalla principal: calendario + eventos del día seleccionado.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static Future<void> abrirFormulario(
    BuildContext context, {
    Evento? evento,
    DateTime? fecha,
  }) {
    final bloc = context.read<AgendaBloc>();
    return Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: bloc,
          child: FormPage(evento: evento, fechaInicial: fecha),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AgendaBloc, AgendaState>(
      listenWhen: (antes, ahora) =>
          ahora.aviso != null && antes.aviso != ahora.aviso,
      listener: (context, state) {
        final aviso = state.aviso!;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(aviso.texto),
              backgroundColor:
                  aviso.esError ? Theme.of(context).colorScheme.error : null,
            ),
          );
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Mi Agenda'),
          actions: [
            IconButton(
              tooltip: 'Ir a hoy',
              icon: const Icon(Icons.today),
              onPressed: () => context
                  .read<AgendaBloc>()
                  .add(DiaSeleccionado(DateTime.now())),
            ),
            IconButton(
              tooltip: 'Recargar',
              icon: const Icon(Icons.refresh),
              onPressed: () =>
                  context.read<AgendaBloc>().add(const AgendaCargada()),
            ),
          ],
        ),
        floatingActionButton: BlocBuilder<AgendaBloc, AgendaState>(
          buildWhen: (a, b) => a.diaSeleccionado != b.diaSeleccionado,
          builder: (context, state) => FloatingActionButton.extended(
            onPressed: () =>
                abrirFormulario(context, fecha: state.diaSeleccionado),
            icon: const Icon(Icons.add),
            label: const Text('Nuevo evento'),
          ),
        ),
        body: BlocBuilder<AgendaBloc, AgendaState>(
          builder: (context, state) {
            return switch (state.status) {
              AgendaStatus.inicial ||
              AgendaStatus.cargando when state.eventos.isEmpty =>
                const Center(child: CircularProgressIndicator()),
              AgendaStatus.error when state.eventos.isEmpty => Center(
                  child: EstadoVacio(
                    icon: Icons.cloud_off,
                    titulo: 'No se pudo cargar la agenda',
                    mensaje: state.error,
                    accion: FilledButton.icon(
                      onPressed: () =>
                          context.read<AgendaBloc>().add(const AgendaCargada()),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reintentar'),
                    ),
                  ),
                ),
              _ => _Contenido(state: state),
            };
          },
        ),
      ),
    );
  }
}

/// Distribución: en pantallas anchas el calendario y la lista van lado a lado.
class _Contenido extends StatelessWidget {
  final AgendaState state;

  const _Contenido({required this.state});

  @override
  Widget build(BuildContext context) {
    final calendario = CalendarioAgenda(
      eventos: state.eventos,
      diaSeleccionado: state.diaSeleccionado,
      onDiaSeleccionado: (dia) =>
          context.read<AgendaBloc>().add(DiaSeleccionado(dia)),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 900) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 420, child: calendario),
                const SizedBox(width: 20),
                Expanded(
                  child: CustomScrollView(slivers: _listaEventos(context)),
                ),
              ],
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: () async =>
              context.read<AgendaBloc>().add(const AgendaCargada()),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                sliver: SliverToBoxAdapter(child: calendario),
              ),
              ..._listaEventos(context, horizontal: 16),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _listaEventos(BuildContext context, {double horizontal = 0}) {
    final eventosDelDia = state.eventosDelDia;
    final texto = Theme.of(context).textTheme;

    return [
      SliverPadding(
        padding: EdgeInsets.fromLTRB(horizontal, 20, horizontal, 12),
        sliver: SliverToBoxAdapter(
          child: Row(
            children: [
              Expanded(
                child: Text(
                  DateFormatter.largo(state.diaSeleccionado),
                  style: texto.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                '${eventosDelDia.length} '
                '${eventosDelDia.length == 1 ? 'evento' : 'eventos'}',
                style: texto.labelLarge,
              ),
            ],
          ),
        ),
      ),
      if (eventosDelDia.isEmpty)
        const SliverToBoxAdapter(
          child: EstadoVacio(
            icon: Icons.event_available,
            titulo: 'Día libre',
            mensaje: 'No hay eventos para este día. Toca "Nuevo evento".',
          ),
        )
      else
        SliverPadding(
          padding: EdgeInsets.fromLTRB(horizontal, 0, horizontal, 96),
          sliver: SliverList.separated(
            itemCount: eventosDelDia.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final evento = eventosDelDia[index];
              return EventoCard(
                evento: evento,
                onTap: () => HomePage.abrirFormulario(context, evento: evento),
                onEliminar: () => confirmarEliminacion(context, evento),
              );
            },
          ),
        ),
    ];
  }
}

/// Pide confirmación y, si el usuario acepta, elimina el evento.
Future<bool> confirmarEliminacion(BuildContext context, Evento evento) async {
  final confirmado = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Eliminar evento'),
      content: Text('¿Seguro que quieres eliminar "${evento.titulo}"?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Eliminar'),
        ),
      ],
    ),
  );
  if (confirmado == true && context.mounted) {
    context.read<AgendaBloc>().add(EventoEliminado(evento.id!));
  }
  return false; // La lista se actualiza desde el BLoC.
}
