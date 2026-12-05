import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_agenda/core/errors/failures.dart';
import 'package:gestor_agenda/core/network/api_client.dart';
import 'package:gestor_agenda/features/planner/data/datasources/agenda_local_datasource.dart';
import 'package:gestor_agenda/features/planner/data/datasources/agenda_remote_datasource.dart';
import 'package:gestor_agenda/features/planner/data/models/evento_model.dart';
import 'package:gestor_agenda/features/planner/data/repositories/agenda_repository_impl.dart';
import 'package:gestor_agenda/features/planner/domain/entities/evento.dart';
import 'package:gestor_agenda/features/planner/domain/entities/hora.dart';
import 'package:gestor_agenda/features/planner/domain/usecases/actualizar_evento.dart';
import 'package:gestor_agenda/features/planner/domain/usecases/crear_evento.dart';
import 'package:gestor_agenda/features/planner/domain/usecases/eliminar_evento.dart';
import 'package:gestor_agenda/features/planner/domain/usecases/listar_eventos.dart';
import 'package:gestor_agenda/features/planner/domain/usecases/obtener_categorias.dart';
import 'package:gestor_agenda/features/planner/presentation/bloc/agenda_bloc.dart';

import 'fake_api.dart';

void main() {
  late AgendaRepositoryImpl repositorio;

  setUp(() {
    repositorio = AgendaRepositoryImpl(
      AgendaRemoteDataSourceImpl(
        ApiClient(crearApiFalsa(), baseUrl: 'https://api.test'),
      ),
      AgendaLocalDataSource(),
    );
  });

  group('EventoModel', () {
    test('convierte el JSON de la API y lo vuelve a armar', () {
      final modelo = EventoModel.fromJson({
        'id': 7,
        'titulo': 'Reunión',
        'descripcion': '',
        'fecha': '2026-12-10',
        'hora_inicio': '08:30:00',
        'hora_fin': null,
        'ubicacion': '',
        'categoria_id': 1,
        'categoria_nombre': 'Trabajo',
        'categoria_color': '#4338CA',
      });

      expect(modelo.horaInicio, const Hora(8, 30));
      expect(modelo.horaFin, isNull);
      expect(modelo.categoria?.nombre, 'Trabajo');
      expect(modelo.toJson()['fecha'], '2026-12-10');
      expect(modelo.toJson()['hora_inicio'], '08:30');
    });
  });

  group('Casos de uso', () {
    final eventoValido = Evento(
      titulo: '  Clase de Dart  ',
      fecha: DateTime(2026, 12, 11),
      horaInicio: const Hora(14, 0),
      horaFin: const Hora(16, 0),
      categoriaId: 1,
    );

    test('CrearEvento guarda y devuelve el evento con id', () async {
      final creado = await CrearEvento(repositorio)(eventoValido);
      expect(creado.id, isNotNull);
      expect(creado.titulo, 'Clase de Dart');
      expect(creado.categoria?.nombre, 'Trabajo');
    });

    test('CrearEvento rechaza título vacío y horas invertidas', () {
      expect(
        () => CrearEvento(repositorio)(eventoValido.copyWith(titulo: '  ')),
        throwsA(isA<ValidationFailure>()),
      );
      expect(
        () => CrearEvento(repositorio)(
          eventoValido.copyWith(horaFin: const Hora(13, 0)),
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('ActualizarEvento y EliminarEvento modifican la agenda', () async {
      final eventos = await ListarEventos(repositorio)();
      final editado = await ActualizarEvento(repositorio)(
        eventos.first.copyWith(titulo: 'Sustentación final'),
      );
      expect(editado.titulo, 'Sustentación final');

      await EliminarEvento(repositorio)(editado.id!);
      expect(await ListarEventos(repositorio)(), isEmpty);
    });

    test('un 404 de la API se convierte en ServerFailure', () {
      expect(
        () => EliminarEvento(repositorio)(999),
        throwsA(
          isA<ServerFailure>().having(
            (f) => f.message,
            'message',
            'Evento no encontrado',
          ),
        ),
      );
    });
  });

  group('AgendaBloc', () {
    AgendaBloc crearBloc() => AgendaBloc(
          ListarEventos(repositorio),
          ObtenerCategorias(repositorio),
          CrearEvento(repositorio),
          ActualizarEvento(repositorio),
          EliminarEvento(repositorio),
          hoy: DateTime(2026, 12, 10),
        );

    test('carga categorías y eventos del día seleccionado', () async {
      final bloc = crearBloc()..add(const AgendaCargada());
      final estado = await bloc.stream
          .firstWhere((s) => s.status == AgendaStatus.listo);

      expect(estado.categorias, hasLength(2));
      expect(estado.eventosDelDia.single.titulo, 'Sustentación Flutter');
      await bloc.close();
    });

    test('al crear un evento se selecciona su día y avisa', () async {
      final bloc = crearBloc()..add(const AgendaCargada());
      await bloc.stream.firstWhere((s) => s.status == AgendaStatus.listo);

      bloc.add(EventoGuardado(Evento(
        titulo: 'Entrega Taller 4',
        fecha: DateTime(2026, 12, 4),
        horaInicio: const Hora(23, 0),
        categoriaId: 2,
      )));
      final estado = await bloc.stream.firstWhere((s) => s.aviso != null);

      expect(estado.aviso!.tipo, TipoOperacion.creado);
      expect(estado.diaSeleccionado, DateTime(2026, 12, 4));
      expect(estado.eventosDelDia.single.titulo, 'Entrega Taller 4');
      await bloc.close();
    });
  });
}
