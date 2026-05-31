import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/quotes.dart';
import '../models/quote.dart';

class StorageService {
  static const _favoritesKey = 'favorites';
  static const _darkModeKey = 'dark_mode';
  static const _notifEnabledKey = 'notif_enabled';
  static const _notifHourKey = 'notif_hour';
  static const _notifMinuteKey = 'notif_minute';
  static const _lastActiveDateKey = 'last_active_date';
  static const _streakKey = 'streak';
  static const _openCountKey = 'open_count';
  static const _rateShownKey = 'rate_reminder_shown';

  static StorageService? _instance;
  late SharedPreferences _prefs;

  StorageService._();

  static Future<StorageService> init() async {
    if (_instance != null) return _instance!;
    _instance = StorageService._();
    _instance!._prefs = await SharedPreferences.getInstance();
    return _instance!;
  }

  static StorageService get instance => _instance!;

  static final favoritesNotifier = ValueNotifier<int>(0);

  Set<int> getFavorites() {
    final raw = _prefs.getString(_favoritesKey);
    if (raw == null) return {};
    final list = jsonDecode(raw) as List;
    return list.map((e) => e as int).toSet();
  }

  Future<void> toggleFavorite(int index) async {
    final favs = getFavorites();
    if (favs.contains(index)) {
      favs.remove(index);
    } else {
      favs.add(index);
    }
    await _prefs.setString(_favoritesKey, jsonEncode(favs.toList()));
    favoritesNotifier.value++;
  }

  bool isFavorite(int index) => getFavorites().contains(index);

  Quote quoteByIndex(int index) => motivationalQuotes[index];

  List<Quote> getFavoriteQuotes() {
    final indices = getFavorites().toList()..sort();
    return indices.map((i) => motivationalQuotes[i]).toList();
  }

  bool getDarkMode() => _prefs.getBool(_darkModeKey) ?? false;

  Future<void> setDarkMode(bool val) => _prefs.setBool(_darkModeKey, val);

  bool getNotificationEnabled() => _prefs.getBool(_notifEnabledKey) ?? false;

  Future<void> setNotificationEnabled(bool val) =>
      _prefs.setBool(_notifEnabledKey, val);

  int getNotificationHour() => _prefs.getInt(_notifHourKey) ?? 8;

  Future<void> setNotificationHour(int val) => _prefs.setInt(_notifHourKey, val);

  int getNotificationMinute() => _prefs.getInt(_notifMinuteKey) ?? 0;

  Future<void> setNotificationMinute(int val) =>
      _prefs.setInt(_notifMinuteKey, val);

  int getStreak() => _prefs.getInt(_streakKey) ?? 0;

  Future<void> setStreak(int val) => _prefs.setInt(_streakKey, val);

  String getLastActiveDate() => _prefs.getString(_lastActiveDateKey) ?? '';

  Future<void> setLastActiveDate(String val) => _prefs.setString(_lastActiveDateKey, val);

  int getOpenCount() => _prefs.getInt(_openCountKey) ?? 0;

  Future<void> setOpenCount(int val) => _prefs.setInt(_openCountKey, val);

  Future<void> incrementOpenCount() => setOpenCount(getOpenCount() + 1);

  bool getRateReminderShown() => _prefs.getBool(_rateShownKey) ?? false;

  Future<void> setRateReminderShown(bool val) => _prefs.setBool(_rateShownKey, val);

  static const _journalKey = 'journal_entries';
  static const _calendarKey = 'reading_calendar';
  static const _widgetCurrentIndexKey = 'widget_current_index';
  static const _dailyDateKey = 'daily_date';
  static const _dailyCountKey = 'daily_count';
  static const _unlockedAchievementsKey = 'unlocked_achievements';

  List<Map<String, dynamic>> getJournalEntries() {
    final raw = _prefs.getString(_journalKey);
    if (raw == null) return [];
    return (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  }

  Future<void> addJournalEntry(int quoteIndex, String date, String text, String quoteText, String quoteAuthor) async {
    final entries = getJournalEntries();
    entries.insert(0, {
      'quoteIndex': quoteIndex,
      'date': date,
      'text': text,
      'quoteText': quoteText,
      'quoteAuthor': quoteAuthor,
    });
    await _prefs.setString(_journalKey, jsonEncode(entries));
  }

  Future<void> deleteJournalEntry(int index) async {
    final entries = getJournalEntries();
    if (index < entries.length) {
      entries.removeAt(index);
      await _prefs.setString(_journalKey, jsonEncode(entries));
    }
  }

  Map<String, int> getReadingCalendar() {
    final raw = _prefs.getString(_calendarKey);
    if (raw == null) return {};
    return (jsonDecode(raw) as Map).map((k, v) => MapEntry(k as String, v as int));
  }

  Future<void> recordReadToday(DateTime now) async {
    final date = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final cal = getReadingCalendar();
    cal[date] = (cal[date] ?? 0) + 1;
    await _prefs.setString(_calendarKey, jsonEncode(cal));
  }

  Future<void> setReadingCalendar(Map<String, int> cal) async =>
      _prefs.setString(_calendarKey, jsonEncode(cal));

  int getWidgetCurrentIndex() => _prefs.getInt(_widgetCurrentIndexKey) ?? -1;

  Future<void> setWidgetCurrentIndex(int val) async =>
      _prefs.setInt(_widgetCurrentIndexKey, val);

  String getDailyDate() => _prefs.getString(_dailyDateKey) ?? '';

  Future<void> setDailyDate(String val) => _prefs.setString(_dailyDateKey, val);

  int getDailyCount() => _prefs.getInt(_dailyCountKey) ?? 0;

  Future<void> setDailyCount(int val) => _prefs.setInt(_dailyCountKey, val);

  Set<String> getUnlockedAchievements() {
    final raw = _prefs.getString(_unlockedAchievementsKey);
    if (raw == null) return {};
    return (jsonDecode(raw) as List).map((e) => e as String).toSet();
  }

  Future<void> setUnlockedAchievements(Set<String> val) =>
      _prefs.setString(_unlockedAchievementsKey, jsonEncode(val.toList()));

  Future<void> updateStreak(DateTime now) async {
    final today = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final lastActive = getLastActiveDate();
    if (lastActive == today) return;
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final yesterdayStr = '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';
    if (lastActive == yesterdayStr) {
      await setStreak(getStreak() + 1);
    } else {
      await setStreak(1);
    }
    await setLastActiveDate(today);
  }
}
