import 'package:flutter_test/flutter_test.dart';
import 'package:jangaboros_apk/services/reminder_worker.dart';

void main() {
  test('schedules the reminder for the next local 18:00', () {
    expect(
      delayUntilReminder(DateTime(2026, 11, 13, 17, 30)),
      const Duration(minutes: 30),
    );
    expect(
      delayUntilReminder(DateTime(2026, 11, 13, 19)),
      const Duration(hours: 23),
    );
  });
}
