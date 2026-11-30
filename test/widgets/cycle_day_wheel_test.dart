import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:aura/data/database/app_database.dart';
import 'package:aura/data/notifications/notification_reconciler.dart';
import 'package:aura/data/repositories/cycle_repository.dart';
import 'package:aura/main.dart' show auraTheme;
import 'package:aura/screens/home_screen.dart';
import 'package:aura/utils/day_key.dart';
import 'package:aura/widgets/cycle_day_wheel.dart';
import 'package:aura/utils/colors.dart';
import 'package:aura/widgets/aura_card.dart';

import '../support/fake_backup.dart';
import '../support/fake_notification_scheduler.dart';

/// Periodos de 5 dias desde 09/07, 05/08 y 03/09 de 2026; hoy 10/09
/// (dia 8, fase folicular).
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

  Future<void> pumpInicio(WidgetTester tester,
      {Brightness brillo = Brightness.light}) async {
    tester.view.physicalSize = const Size(800, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: auraTheme(brillo),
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

  Future<void> tresCiclos() async {
    for (final inicio in ['2026-07-09', '2026-08-05', '2026-09-03']) {
      await periodo(inicio);
    }
  }

  testWidgets('con prediccion: rueda con la fase actual y leyenda en texto',
      (tester) async {
    await tresCiclos();
    await pumpInicio(tester);

    expect(find.byType(CycleDayWheel), findsOneWidget);
    expect(find.text('Día 8'), findsOneWidget);
    expect(find.text('Folicular'), findsOneWidget);
    expect(find.text('Menstruación · días 1 a 5'), findsOneWidget);
    expect(find.text('Folicular · días 6 a 9'), findsOneWidget);
    expect(find.text('Ovulación · días 10 a 15'), findsOneWidget);
    expect(find.text('Lútea · días 16 a 28'), findsOneWidget);
    // La fase actual va en negrita en la leyenda.
    expect(
        tester
            .widget<Text>(find.text('Folicular · días 6 a 9'))
            .style
            ?.fontWeight,
        FontWeight.bold);
    await db.close();
  });

  testWidgets('hoy destacado: el painter recibe una celda de hoy',
      (tester) async {
    await tresCiclos();
    await pumpInicio(tester);

    final wheel = tester.widget<CycleDayWheel>(find.byType(CycleDayWheel));
    expect(wheel.cells.where((c) => c.isToday).length, 1);
    expect(wheel.cells.singleWhere((c) => c.isToday).day, 8);
    expect(find.descendant(
        of: find.byType(CycleDayWheel), matching: find.byType(CustomPaint)),
        findsWidgets);
    await db.close();
  });

  testWidgets('tema claro: degradado aurora presente, sin flores',
      (tester) async {
    await tresCiclos();
    await pumpInicio(tester);

    final aurora = find.byKey(const Key('inicio-aurora'));
    expect(aurora, findsOneWidget);
    final deco = tester.widget<DecoratedBox>(aurora).decoration as BoxDecoration;
    final g = deco.gradient as LinearGradient;
    expect(g.colors,
        [AppColors.auroraTop, AppColors.auroraMid, AppColors.auroraBottom]);
    expect(g.stops, [0, 0.45, 1]);
    expect(g.begin, Alignment.topCenter);
    expect(g.end, Alignment.bottomCenter);
    // Ya no hay imagenes ni el separador con icono.
    expect(find.byType(Image), findsNothing);
    expect(find.byIcon(Icons.local_florist), findsNothing);
    await db.close();
  });

  testWidgets('tema oscuro: sin degradado, fondo plano, sin flores',
      (tester) async {
    await tresCiclos();
    await pumpInicio(tester, brillo: Brightness.dark);

    expect(find.byType(CycleDayWheel), findsOneWidget);
    expect(find.byKey(const Key('inicio-aurora')), findsNothing);
    expect(find.byType(Image), findsNothing);
    expect(find.byIcon(Icons.local_florist), findsNothing);
    await db.close();
  });

  testWidgets('la rueda no lleva tarjeta opaca: deja ver el fondo',
      (tester) async {
    await tresCiclos();
    await pumpInicio(tester);

    expect(find.descendant(
        of: find.byType(CycleDayWheel), matching: find.byType(AuraCard)),
        findsNothing);
    await db.close();
  });

  testWidgets('modo embarazo: la rueda no se renderiza', (tester) async {
    await tresCiclos();
    await repo.startPregnancy('2026-09-03');
    await pumpInicio(tester);

    expect(find.byType(CycleDayWheel), findsNothing);
    await db.close();
  });

  testWidgets('sin prediccion: no hay rueda y no hay errores', (tester) async {
    await pumpInicio(tester);

    expect(find.byType(CycleDayWheel), findsNothing);
    expect(find.text('Aún no hay datos suficientes'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await db.close();
  });
}
