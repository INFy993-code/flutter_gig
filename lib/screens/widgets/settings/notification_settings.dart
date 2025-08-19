import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationSettings extends StatefulWidget {
  const NotificationSettings({Key? key}) : super(key: key);

  @override
  State<NotificationSettings> createState() => _NotificationSettingsState();
}

class _NotificationSettingsState extends State<NotificationSettings> {
  bool pushEnabled = true;
  bool expireNotifEnabled = true;
  bool promiseNotifEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      pushEnabled = prefs.getBool('pushEnabled') ?? true;
      expireNotifEnabled = prefs.getBool('expireNotifEnabled') ?? true;
      promiseNotifEnabled = prefs.getBool('promiseNotifEnabled') ?? true;
    });
  }

  Future<void> _savePrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('pushEnabled', pushEnabled);
    await prefs.setBool('expireNotifEnabled', expireNotifEnabled);
    await prefs.setBool('promiseNotifEnabled', promiseNotifEnabled);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Уведомления',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        Card(
          elevation: 0,
          margin: const EdgeInsets.symmetric(vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          color: theme.cardColor,
          child: Column(
            children: [
              SwitchListTile(
                value: pushEnabled,
                onChanged: (val) {
                  setState(() => pushEnabled = val);
                  _savePrefs();
                },
                title: const Text('Пуш-уведомления (серверные)'),
              ),
              const Divider(height: 0),
              SwitchListTile(
                value: expireNotifEnabled,
                onChanged: (val) {
                  setState(() => expireNotifEnabled = val);
                  _savePrefs();
                },
                title: const Text('Напоминание об окончании срока'),
              ),
              const Divider(height: 0),
              SwitchListTile(
                value: promiseNotifEnabled,
                onChanged: (val) {
                  setState(() => promiseNotifEnabled = val);
                  _savePrefs();
                },
                title: const Text('Напоминание об обещанном платеже'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
