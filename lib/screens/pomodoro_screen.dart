import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import '../data/quotes.dart';
import '../models/quote.dart';

class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({super.key});

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen>
    with SingleTickerProviderStateMixin {
  static const _workSeconds = 25 * 60;
  static const _breakSeconds = 5 * 60;

  int _remaining = _workSeconds;
  bool _isRunning = false;
  bool _isBreak = false;
  int _sessions = 0;
  Timer? _timer;
  late AnimationController _animController;
  final _random = Random();

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animController.dispose();
    super.dispose();
  }

  void _toggleTimer() {
    if (_isRunning) {
      _timer?.cancel();
    } else {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (_remaining <= 1) {
          _timer?.cancel();
          _onComplete();
        }
        setState(() => _remaining--);
      });
    }
    setState(() => _isRunning = !_isRunning);
  }

  void _onComplete() {
    if (_isBreak) {
      setState(() {
        _isBreak = false;
        _remaining = _workSeconds;
        _isRunning = false;
      });
    } else {
      setState(() {
        _sessions++;
        _isBreak = true;
        _remaining = _breakSeconds;
        _isRunning = false;
      });
    }
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _remaining = _workSeconds;
      _isRunning = false;
      _isBreak = false;
    });
  }

  String _formatTime(int secs) {
    final m = (secs ~/ 60).toString().padLeft(2, '0');
    final s = (secs % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Quote _randomQuote() => motivationalQuotes[_random.nextInt(motivationalQuotes.length)];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final progress = _isBreak
        ? 1.0 - (_remaining / _breakSeconds)
        : 1.0 - (_remaining / _workSeconds);
    final quote = _randomQuote();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isBreak ? 'Break Time' : 'Focus Timer'),
        centerTitle: true,
        actions: [
          Text('$_sessions sessions', style: TextStyle(fontSize: 13, color: Colors.grey[600])),
          const SizedBox(width: 16),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Spacer(),
            AnimatedBuilder(
              animation: _animController,
              builder: (context, _) => Transform.scale(
                scale: _isBreak ? 1.0 : (0.95 + _animController.value * 0.05),
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: _isBreak
                          ? [Colors.green.withValues(alpha: 0.2), Colors.teal.withValues(alpha: 0.1)]
                          : [primary.withValues(alpha: 0.15), primary.withValues(alpha: 0.05)],
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 200, height: 200,
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 8,
                          backgroundColor: theme.dividerColor.withValues(alpha: 0.2),
                          color: _isBreak ? Colors.green : primary,
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_formatTime(_remaining), style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: _isBreak ? Colors.green : primary)),
                          Text(_isBreak ? 'Break' : 'Focus', style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 120, height: 48,
                  child: ElevatedButton.icon(
                    onPressed: _toggleTimer,
                    icon: Icon(_isRunning ? Icons.pause : Icons.play_arrow),
                    label: Text(_isRunning ? 'Pause' : 'Start'),
                    style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 48, height: 48,
                  child: IconButton(
                    onPressed: _reset,
                    icon: const Icon(Icons.restart_alt),
                    style: IconButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.format_quote, size: 18, color: primary.withValues(alpha: 0.5)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 400),
                            child: Text('"${quote.text}"', key: ValueKey('${_sessions}_$_isBreak'), style: TextStyle(fontSize: 13, fontStyle: FontStyle.italic, color: theme.colorScheme.onSurface.withValues(alpha: 0.7))),
                          ),
                          const SizedBox(height: 4),
                          Text('— ${quote.author}', style: TextStyle(fontSize: 11, color: theme.colorScheme.onSurface.withValues(alpha: 0.5))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
