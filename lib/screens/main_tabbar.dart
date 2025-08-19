import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../services/reminder_service.dart';
import '../services/firebase.dart';

import 'profile_screen.dart';
import 'services_screen.dart';
import 'points_screen.dart';
import 'login_screen.dart'; // Для возможного выхода, если uid не найден
import 'settings_screen.dart';

class MainScreen extends StatefulWidget {
  final int initialIndex;

  const MainScreen({super.key, this.initialIndex = 0});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
  int _selectedIndex = 0;
  User? _user;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    _fetchUser();

    WidgetsBinding.instance.addObserver(this);

    // После первого кадра — мягко синкнем устройство (не блокируем init)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      PushService.syncDevice(); // без await — достаточно «пнуть» синк
    });
  }

  /// Fetches user from server by stored uid in SharedPreferences.
  /// Updates expire date in SharedPreferences if it's not set.
  /// If user is not found, pushes LoginScreen.
  ///

  Future<void> _fetchUser() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
    });

    final prefs = await SharedPreferences.getInstance();
    final uid = prefs.getString('uid');

    if (uid == null || uid.isEmpty) {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
      return;
    }

    try {
      final fetchedUser = await AuthService().fetchUser(uid);
      if (fetchedUser == null) {
        throw Exception('Пользователь не найден');
      }

      if (!mounted) return;
      setState(() {
        _user = fetchedUser;
        _isLoading = false;
      });
      Provider.of<UserProvider>(context, listen: false).setUser(fetchedUser);

      // Параллельно синхронизируем напоминания и считаем непрочитанные
      await Future.wait([
        ReminderService.syncRemindersWithServer(fetchedUser),
        NotificationService().updateNotificationsCount(
          fetchedUser.uid.toString(),
        ),
      ]);
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showError('Ошибка загрузки профиля: ${e.toString()}');
      }
    }
  }

  void _showError(String msg) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    });
  }

  void _onTabTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Пользователь вернулся — обновим lastSeen
      PushService.syncDevice();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_user == null) {
      return const Scaffold(
        body: Center(child: Text('Пользователь не найден')),
      );
    }

    final screens = [
      ProfileScreen(user: _user!),
      // PointsScreen(),
      ServicesScreen(user: _user!),
      SettingsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: screens),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        selectedItemColor: Theme.of(context).primaryColor,
        unselectedItemColor:
            Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.9) ??
            Colors.white54,
        currentIndex: _selectedIndex,
        onTap: _onTabTapped,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.person_rounded),
            label: 'Профиль',
          ),
          /*    BottomNavigationBarItem(
            icon: Icon(Icons.star_rounded),
            label: 'Баллы',
          ), */
          BottomNavigationBarItem(
            icon: Icon(Icons.apps_rounded),
            label: 'Услуги',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_rounded),
            label: 'Настройки',
          ),
        ],
        selectedLabelStyle: TextStyle(fontWeight: FontWeight.w600),
        unselectedLabelStyle: TextStyle(fontWeight: FontWeight.w400),
      ),
    );
  }
}
