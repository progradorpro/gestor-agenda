import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/entities/evento.dart';
import '../../domain/entities/hora.dart';
import '../bloc/agenda_bloc.dart';
import '../widgets/categoria_selector.dart';
import '../widgets/custom_input.dart';
import '../widgets/selector_tile.dart';
import 'home_page.dart';

/// Formulario para crear un evento nuevo o editar uno existente.
class FormPage extends StatefulWidget {
  final Evento? evento;
  final DateTime? fechaInicial;

  const FormPage({super.key, this.evento, this.fechaInicial});

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _formKey = GlobalKey<FormState>();
  late final _tituloController =
      TextEditingController(text: widget.evento?.titulo);
  late final _descripcionController =
      TextEditingController(text: widget.evento?.descripcion);
  late final _ubicacionController =
      TextEditingController(text: widget.evento?.ubicacion);

  late DateTime _fecha =
      widget.evento?.fecha ?? widget.fechaInicial ?? DateTime.now();
  late Hora _horaInicio = widget.evento?.horaInicio ?? const Hora(8, 0);
  late Hora? _horaFin = widget.evento?.horaFin ?? const Hora(9, 0);
  late int? _categoriaId = widget.evento?.categoriaId;
  String? _errorCategoria;

  bool get _editando => widget.evento != null;

  @override
  void initState() {
    super.initState();
    final categorias = context.read<AgendaBloc>().state.categorias;
    _categoriaId ??= categorias.isNotEmpty ? categorias.first.id : null;
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _descripcionController.dispose();
    _ubicacionController.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035, 12, 31),
    );
    if (fecha != null) setState(() => _fecha = fecha);
  }

  Future<Hora?> _elegirHora(Hora inicial) async {
    final hora = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: inicial.hora, minute: inicial.minuto),
    );
    return hora == null ? null : Hora(hora.hour, hora.minute);
  }

  void _guardar() {
    final formularioValido = _formKey.currentState!.validate();
    setState(() {
      _errorCategoria = _categoriaId == null ? 'Elige una categoría' : null;
    });
    if (!formularioValido || _categoriaId == null) return;

    final evento = Evento(
      id: widget.evento?.id,
      titulo: _tituloController.text.trim(),
      descripcion: _descripcionController.text.trim(),
      fecha: DateFormatter.soloFecha(_fecha),
      horaInicio: _horaInicio,
      horaFin: _horaFin,
      ubicacion: _ubicacionController.text.trim(),
      categoriaId: _categoriaId!,
    );
    context.read<AgendaBloc>().add(EventoGuardado(evento));
  }

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    final horaFinInvalida =
        _horaFin != null && !_horaInicio.esAntesDe(_horaFin!);

    return BlocListener<AgendaBloc, AgendaState>(
      listenWhen: (antes, ahora) =>
          ahora.aviso != null &&
          antes.aviso != ahora.aviso &&
          !ahora.aviso!.esError,
      // Si se guardó o eliminó con éxito, vuelve al calendario.
      listener: (context, _) => Navigator.of(context).pop(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(_editando ? 'Editar evento' : 'Nuevo evento'),
          actions: [
            if (_editando)
              IconButton(
                tooltip: 'Eliminar',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => confirmarEliminacion(context, widget.evento!),
              ),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  CustomInput(
                    controller: _tituloController,
                    label: 'Título *',
                    icon: Icons.title,
                    validator: Validators.titulo,
                  ),
                  const SizedBox(height: 16),
                  CustomInput(
                    controller: _descripcionController,
                    label: 'Descripción',
                    icon: Icons.notes,
                    maxLines: 3,
                    validator: (v) => Validators.maxLength(v, 2000),
                  ),
                  const SizedBox(height: 16),
                  SelectorTile(
                    label: 'Fecha',
                    valor: DateFormatter.largo(_fecha),
                    icon: Icons.calendar_month,
                    onTap: _elegirFecha,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: SelectorTile(
                          label: 'Hora inicio',
                          valor: _horaInicio.formato,
                          icon: Icons.schedule,
                          onTap: () async {
                            final hora = await _elegirHora(_horaInicio);
                            if (hora != null) setState(() => _horaInicio = hora);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SelectorTile(
                          label: 'Hora fin',
                          valor: _horaFin?.formato ?? 'Sin hora',
                          icon: Icons.schedule_outlined,
                          onLimpiar: _horaFin == null
                              ? null
                              : () => setState(() => _horaFin = null),
                          onTap: () async {
                            final hora = await _elegirHora(
                              _horaFin ?? Hora((_horaInicio.hora + 1) % 24, 0),
                            );
                            if (hora != null) setState(() => _horaFin = hora);
                          },
                        ),
                      ),
                    ],
                  ),
                  if (horaFinInvalida)
                    Padding(
                      padding: const EdgeInsets.only(top: 6, left: 12),
                      child: Text(
                        'La hora de fin debe ser posterior a la de inicio',
                        style: texto.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  CustomInput(
                    controller: _ubicacionController,
                    label: 'Ubicación',
                    icon: Icons.place_outlined,
                    textInputAction: TextInputAction.done,
                    validator: (v) => Validators.maxLength(v, 150),
                  ),
                  const SizedBox(height: 20),
                  Text('Categoría', style: texto.titleSmall),
                  const SizedBox(height: 8),
                  BlocBuilder<AgendaBloc, AgendaState>(
                    buildWhen: (a, b) => a.categorias != b.categorias,
                    builder: (context, state) => CategoriaSelector(
                      categorias: state.categorias,
                      seleccionada: _categoriaId,
                      onChanged: (id) => setState(() {
                        _categoriaId = id;
                        _errorCategoria = null;
                      }),
                    ),
                  ),
                  if (_errorCategoria != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        _errorCategoria!,
                        style: texto.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  const SizedBox(height: 32),
                  BlocBuilder<AgendaBloc, AgendaState>(
                    buildWhen: (a, b) => a.guardando != b.guardando,
                    builder: (context, state) => SizedBox(
                      height: 52,
                      child: FilledButton.icon(
                        onPressed:
                            state.guardando || horaFinInvalida ? null : _guardar,
                        icon: state.guardando
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.save_outlined),
                        label: Text(
                          _editando ? 'Guardar cambios' : 'Crear evento',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
