import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:wecare/domain/models/wecare_models.dart';

/// Schedules offline-capable daily local device push notifications for
/// medicines on mobile (Android/iOS), so elders never miss a pill even when
/// Wi-Fi or cellular data is disconnected.
class LocalMedicineNotificationService {
  LocalMedicineNotificationService({bool enablePlatformPlugin = true})
      : _enablePlatformPlugin = enablePlatformPlugin;

  final bool _enablePlatformPlugin;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  int _scheduledCount = 0;

  int get scheduledCount => _scheduledCount;

  Future<void> initialize({
    ValueChanged<String>? onMedicineTakenFromNotification,
  }) async {
    if (_initialized || !_enablePlatformPlugin || kIsWeb) {
      return;
    }

    try {
      tzdata.initializeTimeZones();
      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      const darwinSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      const settings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
      );

      await _plugin.initialize(
        settings: settings,
        onDidReceiveNotificationResponse: (response) {
          final medId = response.payload;
          if (response.actionId == 'take_med' &&
              medId != null &&
              medId.isNotEmpty) {
            onMedicineTakenFromNotification?.call(medId);
          }
        },
      );

      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();

      _initialized = true;
    } catch (e) {
      debugPrint('Local medicine notification init skipped: $e');
    }
  }

  /// Pure helper for computing the next local schedule time for a pill slot.
  @visibleForTesting
  static DateTime nextOccurrence(
    DateTime now, {
    required int hour24,
    required int minute,
  }) {
    final todaySlot = DateTime(now.year, now.month, now.day, hour24, minute);
    if (todaySlot.isAfter(now)) {
      return todaySlot;
    }
    return todaySlot.add(const Duration(days: 1));
  }

  Future<void> syncDailyReminders(List<MedicineItem> medicines) async {
    _scheduledCount = medicines.where((m) => !m.taken).length;
    if (!_initialized || !_enablePlatformPlugin || kIsWeb) {
      return;
    }

    try {
      await _plugin.cancelAll();
      final now = tz.TZDateTime.now(tz.local);

      for (var i = 0; i < medicines.length; i++) {
        final med = medicines[i];
        if (med.taken) continue;

        final nextLocal = nextOccurrence(
          now,
          hour24: med.hour24,
          minute: med.minute,
        );
        final scheduledDate = tz.TZDateTime.from(nextLocal, tz.local);

        const androidDetails = AndroidNotificationDetails(
          'wecare_medicine_alarms',
          'Medicine Reminders (Offline)',
          channelDescription:
              'Daily offline medicine reminders for senior care',
          importance: Importance.max,
          priority: Priority.high,
          actions: <AndroidNotificationAction>[
            AndroidNotificationAction(
              'take_med',
              'I Took This ✓',
              showsUserInterface: true,
            ),
          ],
        );

        const details = NotificationDetails(
          android: androidDetails,
          iOS: DarwinNotificationDetails(presentAlert: true, presentSound: true),
        );

        try {
          await _plugin.zonedSchedule(
            id: 1000 + i,
            title: 'Medicine Time (${med.slotLabel})',
            body: '${med.name} — ${med.dosage}',
            scheduledDate: scheduledDate,
            notificationDetails: details,
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            matchDateTimeComponents: DateTimeComponents.time,
            payload: med.id,
          );
        } catch (_) {
          // Android 14+ falls back cleanly when exact alarm special access isn't enabled.
          await _plugin.zonedSchedule(
            id: 1000 + i,
            title: 'Medicine Time (${med.slotLabel})',
            body: '${med.name} — ${med.dosage}',
            scheduledDate: scheduledDate,
            notificationDetails: details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            matchDateTimeComponents: DateTimeComponents.time,
            payload: med.id,
          );
        }
      }
    } catch (e) {
      debugPrint('Scheduling offline pill notifications skipped: $e');
    }
  }

  Future<void> showInstantPreviewNotification(MedicineItem med) async {
    if (!_initialized || !_enablePlatformPlugin || kIsWeb) {
      return;
    }
    try {
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'wecare_medicine_alarms',
          'Medicine Reminders (Offline)',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(presentAlert: true, presentSound: true),
      );
      await _plugin.show(
        id: 9999,
        title: 'Medicine Reminder (${med.slotLabel})',
        body: '${med.name} • Works even without internet',
        notificationDetails: details,
        payload: med.id,
      );
    } catch (_) {}
  }

  Future<void> showSosAlertNotification({
    required String seniorName,
    required String address,
    required bool isCountdown,
  }) async {
    if (!_initialized || !_enablePlatformPlugin || kIsWeb) {
      return;
    }
    try {
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'wecare_sos_alerts',
          'Emergency SOS Alerts',
          importance: Importance.max,
          priority: Priority.max,
          fullScreenIntent: true,
        ),
        iOS: DarwinNotificationDetails(presentAlert: true, presentSound: true),
      );
      await _plugin.show(
        id: 9110,
        title: isCountdown
            ? 'SOS Triggered: $seniorName (3s Countdown)'
            : 'URGENT SOS: $seniorName Needs Help!',
        body: '$address • Family & Ward 12 RWA alerted.',
        notificationDetails: details,
        payload: 'sos_alert',
      );
    } catch (_) {}
  }
}
