import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';
import '../data/categories.dart';
import '../data/moods.dart';
import '../data/quotes.dart';
import '../models/achievement.dart';
import '../models/quote.dart';
import '../services/storage_service.dart';
import '../widgets/quote_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  bool _shuffleMode = false;
  int _viewCount = 1;
  late List<int> _orderList;
  int _orderPos = 0;
  final _random = Random();
  String _selectedCategory = 'all';
  String _selectedMood = 'all';
  int _favVersion = 0;

  String _todayDate = '';
  int _dailyCount = 0;
  int _streak = 0;
  Set<String> _unlockedAchievements = {};

  int _currentTipIndex = 0;
  Timer? _tipTimer;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  List<int> get _filteredIndices {
    return [
      for (int i = 0; i < motivationalQuotes.length; i++)
        if (_passesCategory(i) && _passesMood(i)) i,
    ];
  }

  bool _passesCategory(int i) {
    if (_selectedCategory == 'all') return true;
    return motivationalQuotes[i].category == _selectedCategory;
  }

  bool _passesMood(int i) {
    if (_selectedMood == 'all') return true;
    final mood = moods.firstWhere((m) => m.id == _selectedMood);
    return mood.categories.contains(motivationalQuotes[i].category);
  }

  @override
  void initState() {
    super.initState();
    _orderList = List.generate(motivationalQuotes.length, (i) => i);
    _orderList.shuffle(_random);
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _initTipTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final widgetData = await HomeWidget.getWidgetData<String>('widget_quote_data', defaultValue: '');
      if (widgetData != null && widgetData.isNotEmpty) {
        try {
          final decoded = jsonDecode(widgetData) as Map<String, dynamic>;
          final idx = decoded['index'] as int;
          if (idx >= 0 && idx < motivationalQuotes.length) {
            _currentIndex = idx;
            await HomeWidget.saveWidgetData('widget_quote_data', '');
          }
        } catch (_) {}
      }
      await _syncWidgetDailyData();
      if (mounted) setState(() {});
      _updateWidget(motivationalQuotes[_currentIndex]);
    });
  }

  @override
  void dispose() {
    _tipTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  void _resetDailyIfNeeded() {
    final now = DateTime.now();
    final today = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    if (_todayDate != today) {
      _todayDate = today;
      final storedDate = StorageService.instance.getDailyDate();
      if (storedDate == today) {
        _dailyCount = StorageService.instance.getDailyCount();
        _unlockedAchievements = StorageService.instance.getUnlockedAchievements();
      } else {
        _dailyCount = 0;
        _unlockedAchievements.clear();
        StorageService.instance.setDailyDate(today);
        StorageService.instance.setDailyCount(0);
        StorageService.instance.setUnlockedAchievements({});
      }
    }
  }

  void _checkAchievements() {
    for (final a in achievements) {
      if (_dailyCount >= a.threshold && !_unlockedAchievements.contains(a.id)) {
        _unlockedAchievements.add(a.id);
        _showAchievementUnlocked(a);
      }
    }
  }

  void _showAchievementUnlocked(Achievement a) {
    final primary = Theme.of(context).colorScheme.primary;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 3),
        backgroundColor: primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        content: Row(
          children: [
            Icon(a.icon, color: Colors.amberAccent, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Achievement Unlocked!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  Text(a.title, style: const TextStyle(fontSize: 13)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAchievementsDialog() {
    final primary = Theme.of(context).colorScheme.primary;
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.emoji_events, size: 48, color: primary),
              const SizedBox(height: 12),
              const Text('Daily Achievements', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('$_dailyCount / 100 quotes read today', style: TextStyle(fontSize: 13, color: Colors.grey[600])),
              const SizedBox(height: 20),
              ...achievements.map((a) {
                final unlocked = _unlockedAchievements.contains(a.id);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(
                          color: unlocked ? Colors.amber.withValues(alpha: 0.2) : Colors.grey.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(a.icon, color: unlocked ? Colors.amber.shade700 : Colors.grey[400], size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(a.title, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: unlocked ? null : Colors.grey[500])),
                            Text(a.description, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                          ],
                        ),
                      ),
                      if (unlocked) Icon(Icons.check_circle, color: Colors.amber.shade700, size: 22),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 8),
              SizedBox(width: double.infinity, child: TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))),
            ],
          ),
        ),
      ),
    );
  }

  List<String> get _uniqueAuthors =>
      motivationalQuotes.map((q) => q.author).toSet().toList();

  static const _dailyMessages = [
    'Every great journey begins with a single step.',
    'Believe you can and you\'re halfway there.',
    'The only way to do great work is to love what you do.',
    'In the middle of difficulty lies opportunity.',
    'Success is not final, failure is not fatal.',
    'What lies behind us and what lies before us are tiny matters compared to what lies within us.',
    'The future belongs to those who believe in the beauty of their dreams.',
    'It does not matter how slowly you go as long as you do not stop.',
    'Happiness is not something ready made. It comes from your own actions.',
    'The best time to plant a tree was 20 years ago. The second best time is now.',
  ];

  static const _tips = [
    'Tap the heart icon to save your favorite quotes',
    'Share quotes directly with friends and family',
    'Switch between Order and Shuffle mode for variety',
    'Filter quotes by category using the chips above',
    'Your daily achievements reset at midnight',
    'Swipe left on a favorite to remove it from the list',
    'Use dark mode for a better night-time experience',
    'Set a daily notification to never miss inspiration',
    'View all achievements by tapping the trophy icon',
    'Restart anytime to begin a fresh journey',
  ];

  String _getDailyMessage() {
    final day = DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays;
    return _dailyMessages[day % _dailyMessages.length];
  }

  String _getAuthorOfDay() {
    final authors = _uniqueAuthors;
    final day = DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays;
    return authors[day % authors.length];
  }

  void _initTipTimer() {
    _tipTimer = Timer.periodic(const Duration(seconds: 8), (_) {
      if (mounted) setState(() => _currentTipIndex = (_currentTipIndex + 1) % _tips.length);
    });
  }

  Widget _buildInfoPanel() {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return Container(
      decoration: BoxDecoration(
        color: primary.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: primary.withValues(alpha: 0.08)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildNextAchievement(),
          const SizedBox(height: 10),
          _buildStatsRow(),
          const SizedBox(height: 10),
          _buildTipRow(),
          const SizedBox(height: 10),
          _buildDailyMessageRow(),
          const SizedBox(height: 10),
          _buildAuthorRow(),
        ],
      ),
    );
  }

  Widget _buildNextAchievement() {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    Achievement? next;
    for (final a in achievements) {
      if (_dailyCount < a.threshold) {
        next = a;
        break;
      }
    }
    if (next == null) return const SizedBox.shrink();

    final remaining = next.threshold - _dailyCount;
    final progress = (_dailyCount / next.threshold).clamp(0.0, 1.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.trending_up, size: 16, color: primary),
            const SizedBox(width: 6),
            Text('Next: "${next.title}"', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: primary)),
            const Spacer(),
            Text('$_dailyCount/${next.threshold}', style: TextStyle(fontSize: 11, color: theme.colorScheme.onSurface.withValues(alpha: 0.5))),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: primary.withValues(alpha: 0.1),
            color: Colors.amber,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          remaining == 1 ? 'Just $remaining more quote!' : '$remaining more quotes to go!',
          style: TextStyle(fontSize: 10.5, color: Colors.grey[500]),
        ),
      ],
    );
  }

  Widget _buildStatsRow() {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return Row(
      children: [
        Icon(Icons.menu_book, size: 15, color: primary.withValues(alpha: 0.7)),
        const SizedBox(width: 5),
        Text('$_dailyCount today', style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
        Container(width: 1, height: 14, margin: const EdgeInsets.symmetric(horizontal: 12), color: theme.dividerColor.withValues(alpha: 0.3)),
        Icon(Icons.local_fire_department, size: 15, color: Colors.orange.withValues(alpha: 0.7)),
        const SizedBox(width: 5),
        Text('$_streak-day streak', style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
      ],
    );
  }

  Widget _buildTipRow() {
    final theme = Theme.of(context);
    final tip = _tips[_currentTipIndex];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.lightbulb_outline, size: 15, color: Colors.amber.shade700),
        const SizedBox(width: 6),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: Text('Tip: $tip', key: ValueKey(_currentTipIndex), style: TextStyle(fontSize: 11.5, color: theme.colorScheme.onSurface.withValues(alpha: 0.55))),
          ),
        ),
      ],
    );
  }

  Widget _buildDailyMessageRow() {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final msg = _getDailyMessage();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.format_quote, size: 15, color: primary.withValues(alpha: 0.5)),
        const SizedBox(width: 6),
        Expanded(
          child: Text('"$msg"', style: TextStyle(fontSize: 11.5, fontStyle: FontStyle.italic, color: theme.colorScheme.onSurface.withValues(alpha: 0.5))),
        ),
      ],
    );
  }

  Widget _buildAuthorRow() {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final author = _getAuthorOfDay();

    return Row(
      children: [
        Icon(Icons.person, size: 15, color: primary.withValues(alpha: 0.6)),
        const SizedBox(width: 6),
        Text('Today\'s featured: ', style: TextStyle(fontSize: 11.5, color: theme.colorScheme.onSurface.withValues(alpha: 0.5))),
        Text(author, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: primary)),
      ],
    );
  }

  void _showJournalDialog(Quote quote) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.auto_stories, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 8),
                  const Text('Reflect on this quote', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 8),
              Text('"${quote.text}" — ${quote.author}', style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.grey[600])),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                autofocus: true,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'What does this mean to you?',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                  const SizedBox(width: 8),
                  FilledButton(onPressed: () {
                    if (controller.text.trim().isNotEmpty) {
                      final now = DateTime.now();
                      final date = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
                      StorageService.instance.addJournalEntry(_currentIndex, date, controller.text.trim(), quote.text, quote.author);
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Journal entry saved!'), duration: Duration(seconds: 2)));
                    }
                  }, child: const Text('Save')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _restart() {
    setState(() {
      _orderList.shuffle(_random);
      _orderPos = 0;
      _currentIndex = _orderList[_orderPos];
      _viewCount = 1;
      _resetDailyIfNeeded();
    });
    _updateWidget(motivationalQuotes[_currentIndex]);
  }

  Future<void> _updateWidget(Quote quote) async {
    final idx = motivationalQuotes.indexOf(quote);
    await HomeWidget.saveWidgetData('quote_text', quote.text);
    if (idx >= 0) {
      await HomeWidget.saveWidgetData('widget_quote_data', jsonEncode({'text': quote.text, 'index': idx}));
    }
    await HomeWidget.updateWidget(androidName: 'QuoteWidgetProvider');
  }

  Future<void> _syncWidgetDailyData() async {
    final now = DateTime.now();
    final today = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    // Only sync if widget has stored data for today
    final widgetDate = await HomeWidget.getWidgetData<String>('widget_daily_date', defaultValue: '');
    final widgetCount = await HomeWidget.getWidgetData<int>('widget_daily_count', defaultValue: 0);

    if (widgetDate == today && (widgetCount ?? 0) > 0) {
      // Merge daily count
      _dailyCount = widgetCount!;
      StorageService.instance.setDailyCount(_dailyCount);
      StorageService.instance.setDailyDate(today);

      // Merge unlocked achievements
      final widgetUnlocked = await HomeWidget.getWidgetData<String>('widget_unlocked_ids', defaultValue: '[]');
      try {
        final list = (jsonDecode(widgetUnlocked!) as List).cast<String>();
        _unlockedAchievements = list.toSet();
        StorageService.instance.setUnlockedAchievements(_unlockedAchievements);
      } catch (_) {}

      // Merge calendar
      final widgetCal = await HomeWidget.getWidgetData<String>('widget_calendar', defaultValue: '{}');
      try {
        final decoded = jsonDecode(widgetCal!) as Map<String, dynamic>;
        final cal = decoded.map((k, v) => MapEntry(k, (v as num).toInt()));
        StorageService.instance.setReadingCalendar(cal);
      } catch (_) {}

      // Merge streak
      final widgetStreak = await HomeWidget.getWidgetData<int>('widget_streak', defaultValue: 0);
      if (widgetStreak != null && widgetStreak > 0) {
        _streak = widgetStreak;
        StorageService.instance.setStreak(_streak);
      }
      final widgetLastRead = await HomeWidget.getWidgetData<String>('widget_last_read', defaultValue: '');
      if (widgetLastRead != null && widgetLastRead.isNotEmpty) {
        StorageService.instance.setLastActiveDate(widgetLastRead);
      }

      // Clear widget daily data to prevent double-counting
      await HomeWidget.saveWidgetData('widget_daily_date', '');
      await HomeWidget.saveWidgetData('widget_daily_count', 0);
      await HomeWidget.saveWidgetData('widget_unlocked_ids', '[]');

      if (mounted) setState(() {});
    } else {
      _todayDate = StorageService.instance.getDailyDate();
      _dailyCount = StorageService.instance.getDailyCount();
      _unlockedAchievements = StorageService.instance.getUnlockedAchievements();
      _streak = StorageService.instance.getStreak();
    }
  }

  void _nextQuote() {
    _resetDailyIfNeeded();
    setState(() {
      if (_shuffleMode) {
        int next;
        do {
          next = _random.nextInt(motivationalQuotes.length);
        } while (next == _currentIndex && motivationalQuotes.length > 1);
        _currentIndex = next;
      } else {
        _orderPos++;
        if (_orderPos >= _orderList.length) {
          _orderList.shuffle(_random);
          _orderPos = 0;
        }
        _currentIndex = _orderList[_orderPos];
      }
      _viewCount++;
      _dailyCount++;
    });
    _checkAchievements();
    _updateWidget(motivationalQuotes[_currentIndex]);
    StorageService.instance.setDailyCount(_dailyCount);
    StorageService.instance.setUnlockedAchievements(_unlockedAchievements);
    StorageService.instance.recordReadToday(DateTime.now());
    StorageService.instance.updateStreak(DateTime.now()).then((_) {
      if (mounted) setState(() => _streak = StorageService.instance.getStreak());
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final quote = motivationalQuotes[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lumina'),
        centerTitle: true,
        actions: [
          Row(
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Text(_shuffleMode ? 'Shuffle' : 'Order', key: ValueKey(_shuffleMode), style: const TextStyle(fontSize: 14)),
              ),
              Switch(value: _shuffleMode, onChanged: (val) => setState(() => _shuffleMode = val)),
            ],
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [primary.withValues(alpha: 0.08), theme.colorScheme.surface, primary.withValues(alpha: 0.05)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      children: categories.map((cat) {
                        final selected = _selectedCategory == cat.id;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(cat.icon, size: 16, color: selected ? Colors.white : cat.color),
                                const SizedBox(width: 6),
                                Text(cat.name),
                              ],
                            ),
                            selected: selected,
                            onSelected: (val) => setState(() {
                              _selectedCategory = cat.id;
                              _orderList = _filteredIndices..shuffle(_random);
                              _orderPos = 0;
                              _currentIndex = _orderList.isEmpty ? 0 : _orderList[0];
                            }),
                            selectedColor: cat.color,
                            checkmarkColor: Colors.white,
                            backgroundColor: cat.color.withValues(alpha: 0.08),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 34,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      children: moods.map((m) {
                        final selected = _selectedMood == m.id;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: FilterChip(
                            label: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(m.icon, size: 14, color: selected ? Colors.white : m.color),
                                const SizedBox(width: 4),
                                Text(m.name, style: TextStyle(fontSize: 12, fontWeight: selected ? FontWeight.w600 : FontWeight.normal)),
                              ],
                            ),
                            selected: selected,
                            onSelected: (val) => setState(() {
                              _selectedMood = m.id;
                              _orderList = _filteredIndices..shuffle(_random);
                              _orderPos = 0;
                              _currentIndex = _orderList.isEmpty ? 0 : _orderList[0];
                            }),
                            selectedColor: m.color,
                            checkmarkColor: Colors.white,
                            backgroundColor: m.color.withValues(alpha: 0.08),
                            visualDensity: VisualDensity.compact,
                            labelPadding: const EdgeInsets.symmetric(horizontal: 6),
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 6),
                  AnimatedBuilder(
                    animation: _pulseAnimation,
                    builder: (context, child) => Transform.scale(scale: _pulseAnimation.value, child: child),
                    child: Icon(Icons.auto_awesome, size: 40, color: primary),
                  ),
                  const SizedBox(height: 4),
                  Text('Stay Inspired', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primary, letterSpacing: 0.5)),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(color: primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.tag, size: 12, color: primary),
                            const SizedBox(width: 3),
                            Text('Quote #$_viewCount', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: primary)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: _showAchievementsDialog,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(color: Colors.amber.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.emoji_events, size: 12, color: Colors.amber.shade700),
                              const SizedBox(width: 3),
                              Text('$_dailyCount', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.amber.shade700)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack), child: child),
                    ),
                    child: QuoteCard(
                      key: ValueKey('${_viewCount}_$_currentIndex'),
                      quote: quote,
                      index: _currentIndex,
                      onFavoriteChanged: () => setState(() => _favVersion++),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Center(
                    child: TextButton.icon(
                      onPressed: () => _showJournalDialog(quote),
                      icon: Icon(Icons.auto_stories, size: 16, color: primary.withValues(alpha: 0.6)),
                      label: Text('Reflect on this quote', style: TextStyle(fontSize: 12, color: primary.withValues(alpha: 0.6))),
                      style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                    ),
                  ),
                  const SizedBox(height: 6),
                  _buildInfoPanel(),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: _nextQuote,
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text('Next Quote', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 4,
                        shadowColor: primary.withValues(alpha: 0.4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 38,
                    child: OutlinedButton.icon(
                      onPressed: _restart,
                      icon: const Icon(Icons.restart_alt, size: 16),
                      label: const Text('Restart', style: TextStyle(fontSize: 13)),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        side: BorderSide(color: primary.withValues(alpha: 0.4)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
