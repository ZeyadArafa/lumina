import 'dart:math';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../data/quotes.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._();
  static NotificationService get instance => _instance;
  NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  final _random = Random();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    await _plugin.initialize(settings);
    _initialized = true;
  }

  Future<void> scheduleDaily(int hour, int minute) async {
    await cancelAll();

    const channelId = 'daily_quote';
    const channelName = 'Daily Quote';
    const channelDesc = 'Sends a motivational quote every morning';

    const androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDesc,
      importance: Importance.high,
      priority: Priority.high,
    );
    const details = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );

    final idx = _random.nextInt(motivationalQuotes.length);
    final quote = motivationalQuotes[idx];

    await _plugin.periodicallyShow(
      0,
      '☀️ Daily Motivation',
      '${quote.text} — ${quote.author}',
      RepeatInterval.daily,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }
}
