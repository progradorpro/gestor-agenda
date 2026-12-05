import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import 'core/network/api_client.dart';
import 'features/planner/data/datasources/agenda_local_datasource.dart';
import 'features/planner/data/datasources/agenda_remote_datasource.dart';
import 'features/planner/data/repositories/agenda_repository_impl.dart';
import 'features/planner/domain/repositories/agenda_repository.dart';
import 'features/planner/domain/usecases/actualizar_evento.dart';
import 'features/planner/domain/usecases/crear_evento.dart';
import 'features/planner/domain/usecases/eliminar_evento.dart';
import 'features/planner/domain/usecases/listar_eventos.dart';
import 'features/planner/domain/usecases/obtener_categorias.dart';
import 'features/planner/presentation/bloc/agenda_bloc.dart';

/// Localizador de servicios (inyección de dependencias con get_it).
final sl = GetIt.instance;

Future<void> initDependencies({http.Client? httpClient}) async {
  // Core
  sl.registerLazySingleton<http.Client>(() => httpClient ?? http.Client());
  sl.registerLazySingleton(() => ApiClient(sl()));

  // Data
  sl.registerLazySingleton<AgendaRemoteDataSource>(
    () => AgendaRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton(() => AgendaLocalDataSource());
  sl.registerLazySingleton<AgendaRepository>(
    () => AgendaRepositoryImpl(sl(), sl()),
  );

  // Domain (casos de uso)
  sl.registerLazySingleton(() => ListarEventos(sl()));
  sl.registerLazySingleton(() => ObtenerCategorias(sl()));
  sl.registerLazySingleton(() => CrearEvento(sl()));
  sl.registerLazySingleton(() => ActualizarEvento(sl()));
  sl.registerLazySingleton(() => EliminarEvento(sl()));

  // Presentation
  sl.registerFactory(() => AgendaBloc(sl(), sl(), sl(), sl(), sl()));
}
