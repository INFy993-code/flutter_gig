import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gigabyte/screens/push_developer/push_developer_screen.dart';

class DeveloperModeHandler extends StatefulWidget {
  const DeveloperModeHandler({Key? key}) : super(key: key);

  @override
  State<DeveloperModeHandler> createState() => _DeveloperModeHandlerState();
}

class _DeveloperModeHandlerState extends State<DeveloperModeHandler> {
  bool _devModeEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadDevModeState();
  }

  Future<void> _loadDevModeState() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _devModeEnabled = prefs.getBool('push_dev_enabled') ?? false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_devModeEnabled) return const SizedBox.shrink();

    return Column(
      children: [
        const SizedBox(height: 16),
        ListTile(
          leading: const Icon(Icons.bug_report, color: Colors.purple),
          title: const Text(
            '🧪 Push Developer',
            style: TextStyle(color: Colors.purple, fontWeight: FontWeight.w600),
          ),
          subtitle: const Text('Тестирование и диагностика push-уведомлений'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Показываем индикатор, что режим активен
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.purple.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'DEV',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.purple.shade700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right),
            ],
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PushDeveloperWrapper(), // 🔥 ИСПОЛЬЗУЙ WRAPPER!
              ),
            );
          },
        ),
      ],
    );
  }
}
