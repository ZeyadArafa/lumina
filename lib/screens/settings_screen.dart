import 'package:flutter/material.dart';
import 'calendar_screen.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _darkMode = false;
  bool _notifEnabled = false;
  int _notifHour = 8;
  int _notifMinute = 0;

  @override
  void initState() {
    super.initState();
    final s = StorageService.instance;
    _darkMode = s.getDarkMode();
    _notifEnabled = s.getNotificationEnabled();
    _notifHour = s.getNotificationHour();
    _notifMinute = s.getNotificationMinute();
  }

  Future<void> _toggleDarkMode(bool val) async {
    await StorageService.instance.setDarkMode(val);
    setState(() => _darkMode = val);
  }

  Future<void> _toggleNotification(bool val) async {
    await StorageService.instance.setNotificationEnabled(val);
    setState(() => _notifEnabled = val);
    if (val) {
      await NotificationService.instance.scheduleDaily(_notifHour, _notifMinute);
    } else {
      await NotificationService.instance.cancelAll();
    }
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _notifHour, minute: _notifMinute),
    );
    if (time != null) {
      await StorageService.instance.setNotificationHour(time.hour);
      await StorageService.instance.setNotificationMinute(time.minute);
      setState(() {
        _notifHour = time.hour;
        _notifMinute = time.minute;
      });
      if (_notifEnabled) {
        await NotificationService.instance.scheduleDaily(time.hour, time.minute);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Dark Mode'),
                  subtitle: const Text('Switch between light and dark theme'),
                  secondary: Icon(_darkMode ? Icons.dark_mode : Icons.light_mode, color: theme.colorScheme.primary),
                  value: _darkMode,
                  onChanged: _toggleDarkMode,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Daily Notification'),
                  subtitle: const Text('Get a motivational quote every morning'),
                  secondary: Icon(Icons.notifications_active, color: theme.colorScheme.primary),
                  value: _notifEnabled,
                  onChanged: _toggleNotification,
                ),
                if (_notifEnabled) ...[
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: Icon(Icons.schedule, color: theme.colorScheme.primary),
                    title: const Text('Notification Time'),
                    subtitle: Text(
                      '${_notifHour.toString().padLeft(2, '0')}:${_notifMinute.toString().padLeft(2, '0')}',
                      style: TextStyle(fontWeight: FontWeight.w600, color: theme.colorScheme.primary),
                    ),
                    trailing: const Icon(Icons.edit_calendar),
                    onTap: _pickTime,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ListTile(
              leading: Icon(Icons.info_outline, color: theme.colorScheme.primary),
              title: const Text('About'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showDialog(
                context: context,
                builder: (ctx) => Dialog(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.auto_awesome, size: 56, color: theme.colorScheme.primary.withValues(alpha: 0.3)),
                        const SizedBox(height: 20),
                        Text(
                          'Zeyad Ayman',
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: theme.colorScheme.primary),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '211009779',
                          style: TextStyle(fontSize: 18, color: theme.colorScheme.onSurface.withValues(alpha: 0.7)),
                        ),
                        const SizedBox(height: 20),
                        Divider(height: 1, color: theme.dividerColor.withValues(alpha: 0.3)),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.school, size: 16, color: theme.colorScheme.primary.withValues(alpha: 0.6)),
                            const SizedBox(width: 8),
                            Text('Supervised by', style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurface.withValues(alpha: 0.5))),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Assoc. Prof. Dr. Ahmed Maher Matar',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: theme.colorScheme.onSurface),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'ENG Heba Fathy',
                          style: TextStyle(fontSize: 13, color: theme.colorScheme.onSurface.withValues(alpha: 0.7)),
                        ),
                        const SizedBox(height: 20),
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ListTile(
              leading: Icon(Icons.calendar_month, color: theme.colorScheme.primary),
              title: const Text('Reading Streak'),
              subtitle: const Text('View your reading history'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CalendarScreen())),
            ),
          ),
          const SizedBox(height: 32),
          Center(
            child: Text('Lumina v1.0', style: TextStyle(color: Colors.grey[500], fontSize: 13)),
          ),
        ],
      ),
    );
  }
}
