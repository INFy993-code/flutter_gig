import 'package:flutter/material.dart';
import 'package:gigabyte/services/reminder_service.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../models/user.dart';
import '../blocks/profile_header.dart';
import '../blocks/balance_card.dart';
import 'services_cards_screen.dart';
import '../components/news_block.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../services/local_notifications_service.dart';
import '../services/firebase.dart';

class ProfileScreen extends StatefulWidget {
  final User user;
  const ProfileScreen({super.key, required this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with AutomaticKeepAliveClientMixin {
  late User _user;
  bool _refreshing = false;
  bool _loading = true;
  bool _inited = false; // <--- Чтобы запускать инициализацию только один раз

  @override
  void initState() {
    super.initState();
    _user = widget.user;
    // Не запускаем _initProfile здесь, а делаем это через didChangeDependencies
    // Это нужно для того, чтобы не повторять инициализацию при каждом rebuild-е, если экран не пересоздается
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_inited) {
      _initProfile();
      _inited = true;
    }
  }

  Future<void> _initProfile() async {
    setState(() => _loading = true);

    try {
      final uid = _user.uid.toString();

      // 1) Проверяем системное разрешение
      final hasPushPermission = await PushService.hasPermission();

      // 2) Если нет разрешения - показываем диалог с котиком
      if (!hasPushPermission) {
        final granted = await _showPushPermissionDialog();

        if (!granted) {
          // Пользователь отказался, но продолжаем работу
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Вы сможете включить уведомления позже в настройках',
                ),
                backgroundColor: Colors.orange,
              ),
            );
          }
        }
      }

      // 3) Логинимся в OneSignal (работает даже без разрешений)
      final pushService = PushService.instance;
      final loginSuccess = await pushService.login(uid);

      if (!loginSuccess) {
        debugPrint('⚠️ OneSignal login failed, but continuing...');
      }

      if (hasPushPermission || await PushService.hasPermission()) {
        await ReminderService.syncRemindersWithServer(_user);
        await NotificationService().updateNotificationsCount(uid);
      }
    } catch (e) {
      debugPrint('❌ Error in _initProfile: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка загрузки профиля'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _refreshUser() async {
    setState(() => _refreshing = true);
    try {
      // 1. Получаем свежего пользователя с сервера
      final freshUser = await AuthService().fetchUser(_user.uid.toString());
      if (!mounted) return;

      // 2. Обновляем локальный state и provider
      setState(() => _user = freshUser);
      Provider.of<UserProvider>(context, listen: false).setUser(freshUser);

      // 3. Синхронизируем напоминания с сервером (чтобы актуализировать, например, дату после оплаты)
      await ReminderService.syncRemindersWithServer(freshUser);
      // 4. Пересоздаём локальное расписание (все старые удалятся, новые создадутся)
      //await ReminderService.scheduleLocalReminders(freshUser.uid.toString());

      // 5. (если нужно) обновляем количество уведомлений
      await NotificationService().updateNotificationsCount(
        freshUser.uid.toString(),
      );
      //синхронизируем устройство для статистики
      await PushService.syncDevice();

      // 6. Показываем пользователю успех (например, зелёный SnackBar)
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Данные успешно обновлены!'),
            backgroundColor: Theme.of(context).colorScheme.secondary,
            duration: const Duration(seconds: 1),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка при обновлении профиля: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  /// Показывает диалог «Хочешь пуши?» и возвращает true, если пользователь
  /// нажал «Разрешить» и onAllow() вернул true.
  Future<bool> _showPushPermissionDialog() async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext dialogContext) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              contentPadding: EdgeInsets.zero,
              backgroundColor: Theme.of(context).cardColor,
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Картинка котика
                  Container(
                    padding: EdgeInsets.only(top: 24, bottom: 16),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        'assets/cat.png',
                        height: 120,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          // Если картинка не загрузилась
                          return Icon(
                            Icons.notifications_active,
                            size: 80,
                            color: Theme.of(context).primaryColor,
                          );
                        },
                      ),
                    ),
                  ),

                  // Заголовок
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      'Включить уведомления?',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        color: Theme.of(context).textTheme.headlineSmall?.color,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  SizedBox(height: 12),

                  // Описание
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      'Мы будем присылать только важные уведомления:\n'
                      '• Напоминания об оплате\n'
                      '• Информацию о балансе\n'
                      '• Важные новости сервиса',
                      style: TextStyle(
                        fontSize: 15,
                        color: Theme.of(context).textTheme.bodyMedium?.color,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.left,
                    ),
                  ),

                  SizedBox(height: 24),

                  // Кнопки
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Кнопка "Разрешить"
                        ElevatedButton.icon(
                          icon: Icon(Icons.notifications_active_rounded),
                          label: Text(
                            'Разрешить уведомления',
                            style: TextStyle(fontSize: 16),
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () async {
                            // Показываем индикатор загрузки
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (context) =>
                                  Center(child: CircularProgressIndicator()),
                            );

                            // Запрашиваем разрешение
                            final granted =
                                await PushService.requestPermission();

                            // Убираем индикатор
                            Navigator.of(context).pop();

                            // Закрываем диалог с результатом
                            Navigator.of(dialogContext).pop(granted);
                          },
                        ),

                        SizedBox(height: 8),

                        // Кнопка "Не сейчас"
                        TextButton(
                          child: Text(
                            'Не сейчас',
                            style: TextStyle(fontSize: 15),
                          ),
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 12),
                          ),
                          onPressed: () {
                            Navigator.of(dialogContext).pop(false);
                          },
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 16),
                ],
              ),
            );
          },
        ) ??
        false; // Если диалог закрыт без выбора - возвращаем false
  }

  // Для pull-to-refresh вызываем именно обновление данных пользователя!
  Future<void> _refreshAll() => _refreshUser();

  @override
  Widget build(BuildContext context) {
    super.build(context); // Для AutomaticKeepAliveClientMixin!
    final theme = Theme.of(context);
    final bg = theme.scaffoldBackgroundColor;

    if (_loading) {
      return Scaffold(
        backgroundColor: bg,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: bg,
      body: Stack(
        children: [
          SafeArea(
            child: RefreshIndicator(
              color: theme.primaryColor,
              onRefresh: _refreshUser,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ProfileHeader(fio: _user.fio, uid: _user.uid.toString()),
                      BalanceCard(
                        balance: _user.deposit,
                        fio: _user.fio,
                        tariff: _user.tariff,
                        creditDate: _user.creditDate,
                        expireDate: _user.expire,
                        uid: _user.uid.toString(),
                        points: 1234,
                      ),
                      ServicesCardsScreen(
                        creditDate: _user.creditDate,
                        user: _user,
                        onPromisePaymentOpened: () async {
                          await _refreshUser(); // чтобы и после оплаты всё обновить!
                        },
                      ),
                      NewsBlock(key: ValueKey(_refreshing)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          /* if (_refreshing)
            // Прозрачная затемняющая подложка + лоадер
            Container(
              color: Colors.black.withOpacity(0.25),
              child: const Center(child: CircularProgressIndicator()),
            ), */
        ],
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}
