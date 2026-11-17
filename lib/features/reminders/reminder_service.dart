import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../runs/run_store.dart';
import 'reminder_plan.dart';

const _prefKey = 'reminders_on';

class RemindersEnabled extends Notifier<bool> {
  @override
  bool build() => ref.read(prefsProvider).getBool(_prefKey) ?? false;

  void set(bool v) {
    state = v;
    ref.read(prefsProvider).setBool(_prefKey, v);
  }
}

final remindersEnabledProvider = NotifierProvider<RemindersEnabled, bool>(
  RemindersEnabled.new,
);

final reminderServiceProvider = Provider<ReminderService>(
  (ref) => ReminderService(ref),
);

/// Schedules on-device alarms. Nothing leaves the phone.
class ReminderService {
  ReminderService(this._ref);
  final Ref _ref;

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<void> init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    _ready = true;
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  /// Asks for the Android 13+ notification permission.
  Future<bool> requestPermission() async {
    await init();
    return await _android?.requestNotificationsPermission() ?? false;
  }

  Future<bool> hasPermission() async {
    await init();
    return await _android?.areNotificationsEnabled() ?? false;
  }

  /// Rebuilds all pending reminders from current state.
  Future<void> sync() async {
    await init();
    await _plugin.cancelAllPendingNotifications();
    if (!_ref.read(remindersEnabledProvider)) return;
    final run = _ref.read(appDataProvider).active;
    if (run == null) return;
    if (!await hasPermission()) return;

    final schedule = _ref.read(scheduleProvider);
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'daily_tasks',
        'Daily task reminders',
        channelDescription: 'Reminders for each session in your 90-day plan',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );
    for (final r in planReminders(schedule, run, DateTime.now())) {
      await _plugin.zonedSchedule(
        id: r.id,
        title: r.title,
        body: r.body,
        // Absolute instant; no device time-zone lookup needed.
        scheduledDate: tz.TZDateTime.from(r.at, tz.UTC),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }
}
