import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:aura/data/database/app_database.dart';
import 'package:aura/data/notifications/notification_reconciler.dart';
import 'package:aura/data/repositories/cycle_repository.dart';
import 'package:aura/screens/home_screen.dart';
import 'package:aura/utils/day_key.dart';
import 'package:aura/widgets/cycle_phase_ring.dart';

import '../support/fake_backup.dart';
import '../support/fake_notification_scheduler.dart';

/// Anillo de fases en Inicio. Periodos de 5 dias desde 09/07, 05/08 y
/// 03/09 de 2026; hoy 10/09 (dia 8 del ciclo, fase folicular).
void main() {
  setUpAll(() async {
    await initializeDateFormatting();
  });

  late AppDatabase db;
  late CycleRepository repo;
  final fecha = DateTime(2026, 9, 10, 11, 20);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory(setup: enableForeignKeys));
    repo = CycleRepository(db);
  });

  Future<void> periodo(String inicio) async {
    final fechas = [for (var i = 0; i < 5; i++) DayKey.addDays(inicio, i)];
    await repo.markPeriodDays(fechas);
    await repo.closePeriod(inicio, fechas.last, today: fechas.last);
  }

  Future<void> pumpInicio(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: HomeScreen(
          repository: repo,
          clock: () => fecha,
          reconciler: NotificationReconciler(repo, FakeNotificationScheduler(),
              clock: () => fecha),
          reminderStore: FakeBackupReminderStore(clock: () => fecha),
          backupService: FakeBackupService(repo),
          fileGateway: FakeBackupFileGateway(),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('con prediccion: centro con dia y fase, y leyenda con rangos',
      (tester) async {
    for (final inicio in ['2026-07-09', '2026-08-05', '2026-09-03']) {
      await periodo(inicio);
    }
    await pumpInicio(tester);

    expect(find.byType(CyclePhaseRing), findsOneWidget);
    expect(find.text('Día 8'), findsOneWidget);
    // Fase actual al centro (ademas de la leyenda).
    expect(find.text('Folicular'), findsOneWidget);
    expect(find.text('Menstruación · días 1 a 5'), findsOneWidget);
    expect(find.text('Folicular · días 6 a 9'), findsOneWidget);
    expect(find.text('Ovulación · días 10 a 15'), findsOneWidget);
    expect(find.text('Lútea · días 16 a 28'), findsOneWidget);
    // La fase actual (Folicular) va en negrita; las demas no.
    final actual = tester.widget<Text>(find.text('Folicular · días 6 a 9'));
    expect(actual.style?.fontWeight, FontWeight.bold);
    final otra = tester.widget<Text>(find.text('Lútea · días 16 a 28'));
    expect(otra.style?.fontWeight, FontWeight.normal);
    await db.close();
  });

  testWidgets('modo embarazo: la seccion no se renderiza', (tester) async {
    for (final inicio in ['2026-07-09', '2026-08-05', '2026-09-03']) {
      await periodo(inicio);
    }
    await repo.startPregnancy('2026-09-03');
    await pumpInicio(tester);

    expect(find.byType(CyclePhaseRing), findsNothing);
    await db.close();
  });

  testWidgets('sin prediccion: no hay anillo y no hay errores', (tester) async {
    await pumpInicio(tester);

    expect(find.byType(CyclePhaseRing), findsNothing);
    expect(find.text('Aún no hay datos suficientes'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await db.close();
  });
}
