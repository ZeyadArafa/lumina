import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';
import 'data/quotes.dart';
import 'screens/favorites_screen.dart';
import 'screens/home_screen.dart';
import 'screens/journal_screen.dart';
import 'screens/pomodoro_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';
import 'services/notification_service.dart';
import 'services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.init();
  await NotificationService.instance.init();
  final darkMode = StorageService.instance.getDarkMode();
  final notifEnabled = StorageService.instance.getNotificationEnabled();
  if (notifEnabled) {
    final h = StorageService.instance.getNotificationHour();
    final m = StorageService.instance.getNotificationMinute();
    await NotificationService.instance.scheduleDaily(h, m);
  }
  StorageService.instance.incrementOpenCount();

  // Save all quotes to HomeWidgetPreferences for native widget access
  final allQuotesJson = jsonEncode(
    motivationalQuotes.asMap().entries.map((e) => {
      'text': e.value.text,
      'index': e.key,
    }).toList(),
  );
  await HomeWidget.saveWidgetData('all_quotes', allQuotesJson);

  runApp(QuoteApp(initialDarkMode: darkMode));
}

class QuoteApp extends StatefulWidget {
  final bool initialDarkMode;
  const QuoteApp({super.key, required this.initialDarkMode});

  @override
  State<QuoteApp> createState() => _QuoteAppState();

  // ignore: library_private_types_in_public_api
  static _QuoteAppState of(BuildContext context) =>
      context.findAncestorStateOfType<_QuoteAppState>()!;
}

class _QuoteAppState extends State<QuoteApp> {
  late bool _darkMode;

  bool get isDarkMode => _darkMode;

  @override
  void initState() {
    super.initState();
    _darkMode = widget.initialDarkMode;
  }

  void toggleTheme(bool val) {
    setState(() => _darkMode = val);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lumina',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.light,
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      themeMode: _darkMode ? ThemeMode.dark : ThemeMode.light,
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/home': (context) => const MainShell(),
      },
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell>
    with WidgetsBindingObserver {
  int _page = 0;

  final _screens = const [
    HomeScreen(),
    FavoritesScreen(),
    JournalScreen(),
    PomodoroScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkRateReminder();
    }
  }

  void _checkRateReminder() {
    final s = StorageService.instance;
    final count = s.getOpenCount();
    if (count >= 5 && !s.getRateReminderShown()) {
      s.setRateReminderShown(true);
      showDialog(
        context: context,
        builder: (ctx) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.star_rate, size: 56, color: Colors.amber.shade600),
                const SizedBox(height: 16),
                const Text('Enjoying the App?', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(
                  'If you find Lumina helpful, please take a moment to rate it. Your support keeps us inspired!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.star, size: 18),
                    label: const Text('Rate the App'),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Maybe Later'),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _page, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _page,
        onDestinationSelected: (i) => setState(() => _page = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Quotes'),
          NavigationDestination(icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite), label: 'Favorites'),
          NavigationDestination(icon: Icon(Icons.auto_stories_outlined), selectedIcon: Icon(Icons.auto_stories), label: 'Journal'),
          NavigationDestination(icon: Icon(Icons.timer_outlined), selectedIcon: Icon(Icons.timer), label: 'Focus'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}
