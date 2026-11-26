import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:aura/domain/notification_planner.dart';
import 'package:aura/utils/notifications.dart';

void main() {
  test('scheduleModeFor: pastilla', () {
    final scheduler = FlutterLocalNotificationsScheduler();
    expect(scheduler.scheduleModeFor(NotificationKind.pillReminder, true), AndroidScheduleMode.exactAllowWhileIdle);
    expect(scheduler.scheduleModeFor(NotificationKind.pillReminder, false), AndroidScheduleMode.inexactAllowWhileIdle);
  });

  test('scheduleModeFor: anticonceptivo', () {
    final scheduler = FlutterLocalNotificationsScheduler();
    expect(scheduler.scheduleModeFor(NotificationKind.contraceptiveReminder, true), AndroidScheduleMode.exactAllowWhileIdle);
    expect(scheduler.scheduleModeFor(NotificationKind.contraceptiveReminder, false), AndroidScheduleMode.inexactAllowWhileIdle);
  });

  test('scheduleModeFor: otros', () {
    final scheduler = FlutterLocalNotificationsScheduler();
    expect(scheduler.scheduleModeFor(NotificationKind.periodReminder, true), AndroidScheduleMode.inexactAllowWhileIdle);
    expect(scheduler.scheduleModeFor(NotificationKind.fertileWindowReminder, true), AndroidScheduleMode.inexactAllowWhileIdle);
  });
}
