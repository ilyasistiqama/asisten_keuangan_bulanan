import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../data/repository.dart';

/// Daily reminder at the configured time, shown only when no expense was
/// recorded that day.
///
/// Scheduled as one-shot notifications for the next [_days] days. Whenever data
/// changes the schedule is rebuilt, so today's reminder is skipped once an
/// expense exists for today.
class Reminder {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _firstId = 1000;
  static const _days = 14;

  Future<void> init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Asia/Makassar'));
    }
    await _plugin.initialize(
      settings: const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')),
    );
    _ready = true;
  }

  Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    return await android?.requestNotificationsPermission() ?? true;
  }

  Future<void> reschedule(Repository repo) async {
    if (!_ready) return;
    for (var i = 0; i < _days; i++) {
      await _plugin.cancel(id: _firstId + i);
    }
    if (await repo.getSetting(SettingKey.reminderEnabled) != 'true') return;

    final parts = (await repo.getSetting(SettingKey.reminderTime) ?? '21:00').split(':');
    final hour = int.tryParse(parts.first) ?? 21;
    final minute = int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0;
    final now = tz.TZDateTime.now(tz.local);
    final recordedToday = await repo.hasExpenseOn(DateTime.now());

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'daily_reminder',
        'Pengingat catat harian',
        channelDescription: 'Mengingatkan jika hari ini belum ada catatan pengeluaran',
      ),
    );

    for (var i = 0; i < _days; i++) {
      final at = tz.TZDateTime(tz.local, now.year, now.month, now.day + i, hour, minute);
      if (!at.isAfter(now)) continue;
      if (i == 0 && recordedToday) continue;
      await _plugin.zonedSchedule(
        id: _firstId + i,
        scheduledDate: at,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: 'Belum ada catatan hari ini',
        body: 'Ada pengeluaran hari ini? Catat sebentar biar sisa pos tetap akurat.',
      );
    }
  }
}
