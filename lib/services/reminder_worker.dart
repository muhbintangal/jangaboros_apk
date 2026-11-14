import 'package:flutter/widgets.dart';
import 'package:workmanager/workmanager.dart';

import '../core/constants.dart';
import '../data/database/app_database.dart';
import '../data/repositories/transaksi_repository.dart';
import 'notification_service.dart';

const String dailyReminderTask = 'daily_transaction_reminder';
const String dailyReminderUniqueName = 'daily_transaction_reminder_18';

Duration delayUntilReminder(DateTime now, {int hour = reminderHour}) {
  var nextRun = DateTime(now.year, now.month, now.day, hour);
  if (!nextRun.isAfter(now)) {
    nextRun = nextRun.add(const Duration(days: 1));
  }
  return nextRun.difference(now);
}

@pragma('vm:entry-point')
void reminderCallbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    if (taskName != dailyReminderTask) return true;
    WidgetsFlutterBinding.ensureInitialized();
    final notificationService = NotificationService();
    await notificationService.inisialisasi();
    final worker = ReminderWorker(
      transaksiRepository: TransaksiRepository(await AppDatabase().database),
      notificationService: notificationService,
    );
    await worker.jalankan();
    return true;
  });
}

class ReminderWorker {
  ReminderWorker({
    required this.transaksiRepository,
    required this.notificationService,
  });

  final TransaksiRepository transaksiRepository;
  final NotificationService notificationService;

  Future<void> jadwalHarian() async {
    final now = DateTime.now();
    await Workmanager().registerPeriodicTask(
      dailyReminderUniqueName,
      dailyReminderTask,
      frequency: const Duration(hours: 24),
      initialDelay: delayUntilReminder(now),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
    );
  }

  Future<void> jalankan({DateTime? today}) async {
    if (!await notificationService.izinDiberikan()) return;
    if (!await transaksiRepository.adaTransaksiHariIni(today: today)) {
      await notificationService.tampilkanPengingat();
    }
  }
}
