import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final cal = StorageService.instance.getReadingCalendar();

    final now = DateTime.now();
    final totalWeeks = 14;
    final startDate = DateTime(now.year, now.month, now.day - totalWeeks * 7 + 1);
    final todayStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final totalReads = cal.values.fold(0, (a, b) => a + b);
    final daysActive = cal.keys.length;
    final maxCount = cal.values.isEmpty ? 1 : cal.values.reduce((a, b) => a > b ? a : b);

    Color cellColor(int? count) {
      if (count == null || count == 0) return Colors.grey.withValues(alpha: 0.08);
      final intensity = (count / maxCount).clamp(0.0, 1.0);
      return Color.lerp(Colors.green.withValues(alpha: 0.2), Colors.green, intensity)!;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Reading Streak'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Icon(Icons.local_fire_department, size: 32, color: Colors.orange),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${StorageService.instance.getStreak()}', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: primary)),
                  Text('day streak', style: TextStyle(fontSize: 13, color: Colors.grey[600])),
                ],
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('$totalReads', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: primary)),
                  Text('total reads', style: TextStyle(fontSize: 13, color: Colors.grey[600])),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('${daysActive.toString()} days active', style: TextStyle(fontSize: 14, color: Colors.grey[600])),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: theme.dividerColor.withValues(alpha: 0.2)),
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: List.generate(7, (i) {
                    const days = ['Mon', '', 'Wed', '', 'Fri', '', 'Sun'];
                    return SizedBox(
                      width: (MediaQuery.of(context).size.width - 104) / 7,
                      child: Text(days[i], style: TextStyle(fontSize: 9, color: Colors.grey[500]), textAlign: TextAlign.center),
                    );
                  }),
                ),
                const SizedBox(height: 4),
                ...List.generate(totalWeeks, (week) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Row(
                      children: List.generate(7, (day) {
                        final d = startDate.add(Duration(days: week * 7 + day));
                        if (d.isAfter(now)) return const SizedBox(width: 0, height: 0);
                        final dateStr = '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
                        final count = cal[dateStr];
                        final isToday = dateStr == todayStr;
                        return Container(
                          width: (MediaQuery.of(context).size.width - 104) / 7,
                          height: 18,
                          margin: const EdgeInsets.symmetric(horizontal: 1),
                          decoration: BoxDecoration(
                            color: cellColor(count),
                            borderRadius: BorderRadius.circular(3),
                            border: isToday ? Border.all(color: primary, width: 1.5) : null,
                          ),
                        );
                      }),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Less', style: TextStyle(fontSize: 11, color: Colors.grey[500])),
              const SizedBox(width: 4),
              ...List.generate(5, (i) => Container(
                width: 14, height: 14,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: cellColor(i == 0 ? 0 : (maxCount * i / 4).round()),
                  borderRadius: BorderRadius.circular(3),
                ),
              )),
              const SizedBox(width: 4),
              Text('More', style: TextStyle(fontSize: 11, color: Colors.grey[500])),
            ],
          ),
        ],
      ),
    );
  }
}
