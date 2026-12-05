import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gestor_agenda/injection_container.dart';
import 'package:gestor_agenda/main.dart';

import 'features/planner/fake_api.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_CO');
    await initDependencies(httpClient: crearApiFalsa());
  });

  testWidgets('muestra el calendario y abre el formulario', (tester) async {
    await tester.pumpWidget(const GestorAgendaApp());
    await tester.pumpAndSettle();

    expect(find.text('Mi Agenda'), findsOneWidget);
    expect(find.text('Nuevo evento'), findsOneWidget);

    await tester.tap(find.text('Nuevo evento'));
    await tester.pumpAndSettle();

    expect(find.text('Crear evento'), findsOneWidget);
    expect(find.text('Trabajo'), findsOneWidget);

    // Sin título no se puede guardar.
    await tester.ensureVisible(find.text('Crear evento'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Crear evento'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Título *'));
    await tester.pumpAndSettle();
    expect(find.text('El título es obligatorio'), findsOneWidget);
  });

  testWidgets('edita un evento existente', (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const GestorAgendaApp());
    await tester.pumpAndSettle();

    // El evento de prueba está el 10 de diciembre de 2026.
    final hoy = DateTime.now();
    final meses = (2026 - hoy.year) * 12 + (12 - hoy.month);
    for (var i = 0; i < meses.abs(); i++) {
      await tester.tap(find.byTooltip(meses > 0 ? 'Mes siguiente' : 'Mes anterior'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('10'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sustentación Flutter'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Sustentación final');
    await tester.tap(find.text('Guardar cambios'));
    await tester.pumpAndSettle();

    expect(find.text('Mi Agenda'), findsOneWidget);
    expect(find.text('Sustentación final'), findsOneWidget);
  });
}
