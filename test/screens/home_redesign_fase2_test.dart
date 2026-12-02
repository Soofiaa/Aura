import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:aura/data/database/app_database.dart';
import 'package:aura/data/notifications/notification_reconciler.dart';
import 'package:aura/data/repositories/cycle_repository.dart';
import 'package:aura/screens/home_screen.dart';
import 'package:aura/screens/main_navigation_screen.dart';
import 'package:aura/utils/day_key.dart';
import 'package:aura/widgets/cycle_day_wheel.dart';

import '../support/fake_notification_scheduler.dart';

/// Rediseño floral, Fase 2: composicion de Inicio y navegacion flotante.
///
/// Datos inventados: periodos de 5 dias cerrados el 09/07, 05/08 y 03/09
/// de 2026 (tres ciclos completos; confianza media). Con esos datos y
/// hoy 20/09/2026, la prediccion queda activa fuera del periodo: la
/// rueda se ve y la tarjeta grande no.
void main() {
  late AppDatabase db;
  late CycleRepository repo;

  setUpAll(() async => initializeDateFormatting());

  setUp(() {
    db = AppDatabase.forTesting(
        NativeDatabase.memory(setup: enableForeignKeys));
    repo = CycleRepository(db);
  });

  Future<void> seedTresCiclos() async {
    for (final inicio in ['2026-07-09', '2026-08-05', '2026-09-03']) {
      await repo.markPeriodDays(
          [for (var i = 0; i < 5; i++) DayKey.addDays(inicio, i)]);
      await repo.closePeriod(
          inicio, DayKey.addDays(inicio, 4), today: DayKey.addDays(inicio, 4));
    }
  }

  Future<void> pumpInicio(WidgetTester tester, String hoy,
      {Size size = const Size(800, 2400)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final fecha = DateTime.parse(hoy);
    await tester.pumpWidget(MaterialApp(
      home: HomeScreen(
        repository: repo,
        clock: () => fecha,
        reconciler: NotificationReconciler(
            repo, FakeNotificationScheduler(),
            clock: () => fecha),
      ),
    ));
    await tester.pumpAndSettle();
  }

  group('estado con rueda (3 ciclos, hoy 20/09)', () {
    testWidgets('el saludo esta y precede a la rueda', (tester) async {
      await seedTresCiclos();
      await pumpInicio(tester, '2026-09-20');
      final saludo = find.byKey(const Key('inicio-saludo'));
      final rueda = find.byType(CycleDayWheel);
      expect(saludo, findsOneWidget);
      expect(find.descendant(of: saludo, matching: find.text('Hola')),
          findsOneWidget);
      expect(rueda, findsOneWidget);
      expect(tester.getBottomLeft(saludo).dy,
          lessThanOrEqualTo(tester.getTopLeft(rueda).dy));
      await db.close();
    });

    testWidgets('sin tarjeta grande de prediccion y con la franja',
        (tester) async {
      await seedTresCiclos();
      await pumpInicio(tester, '2026-09-20');
      // La franja reemplaza la tarjeta grande: el titulo de la tarjeta
      // ("Tu ciclo actual") no esta.
      expect(find.text('Tu ciclo actual'), findsNothing);
      expect(find.byKey(const Key('inicio-franja-prediccion')), findsOneWidget);
      expect(find.textContaining('Próximo período:'), findsOneWidget);
      expect(find.textContaining('Estimado:'), findsOneWidget);
      expect(find.textContaining('Confianza:'), findsOneWidget);
      await db.close();
    });

    testWidgets('las dos acciones estan en una fila del mismo ancho',
        (tester) async {
      await seedTresCiclos();
      await pumpInicio(tester, '2026-09-20');
      final meLlego = find.widgetWithText(ElevatedButton, 'Me llegó hoy');
      final registrar = find.widgetWithText(ElevatedButton, 'Registrar día');
      expect(meLlego, findsOneWidget);
      expect(registrar, findsOneWidget);
      // En la misma fila: y iguales.
      expect(tester.getCenter(meLlego).dy, tester.getCenter(registrar).dy);
      // Mismo ancho (Expanded en Row).
      expect(tester.getSize(meLlego).width, tester.getSize(registrar).width);
      await db.close();
    });
  });

  testWidgets('sin datos (sin rueda): conserva la tarjeta de prediccion',
      (tester) async {
    await pumpInicio(tester, '2026-09-20');
    expect(find.byType(CycleDayWheel), findsNothing);
    expect(find.text('Aún no hay datos suficientes'), findsOneWidget);
    expect(find.byKey(const Key('inicio-franja-prediccion')), findsNothing);
    // El saludo se ve tambien en este estado.
    expect(find.byKey(const Key('inicio-saludo')), findsOneWidget);
    await db.close();
  });

  testWidgets('navegacion: pildora flotante con margen, no pegada al borde',
      (tester) async {
    cycleRepository = repo;
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: MainNavigationScreen()));
    await tester.pumpAndSettle();

    final pildora = find.byKey(const Key('nav-flotante'));
    expect(pildora, findsOneWidget);
    final bar = find.byType(NavigationBar);
    final rect = tester.getRect(bar);
    final pantalla = tester.view.physicalSize.width / tester.view.devicePixelRatio;
    // Despegada por 16 dp a cada lado (ver main_navigation_screen).
    expect(rect.left, greaterThanOrEqualTo(16));
    expect(rect.right, lessThanOrEqualTo(pantalla - 16));
    // Y de los 12 dp del borde inferior.
    final altoPantalla = tester.view.physicalSize.height / tester.view.devicePixelRatio;
    expect(rect.bottom, lessThanOrEqualTo(altoPantalla - 12));
    await db.close();
  });
}
