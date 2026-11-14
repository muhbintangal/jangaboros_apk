import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:permission_handler/permission_handler.dart';

class NotificationService {
  NotificationService({
    FlutterLocalNotificationsPlugin? plugin,
    FlutterSecureStorage? storage,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
       _storage = storage ?? const FlutterSecureStorage();

  final FlutterLocalNotificationsPlugin _plugin;
  final FlutterSecureStorage _storage;
  static const String _permissionRequestedKey =
      'notification_permission_requested';

  Future<void> inisialisasi() async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
      ),
    );
  }

  Future<bool> mintaIzin() async {
    var status = await Permission.notification.status;
    final alreadyRequested =
        await _storage.read(key: _permissionRequestedKey) == 'true';
    if (!status.isGranted && !alreadyRequested) {
      status = await Permission.notification.request();
      await _storage.write(key: _permissionRequestedKey, value: 'true');
    }
    return status.isGranted;
  }

  Future<bool> izinDiberikan() async => Permission.notification.isGranted;

  Future<void> tampilkanPengingat() async {
    await _plugin.show(
      id: 1800,
      title: 'JanganBoros',
      body: 'Hari ini kamu belum mencatat. Segera catat!',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'pengingat_harian',
          'Pengingat harian',
          channelDescription: 'Pengingat untuk mencatat transaksi harian',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      ),
    );
  }
}
