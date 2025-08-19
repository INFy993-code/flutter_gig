import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';
import '../services/store/user_store.dart';
import '../services/firebase.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import 'main_tabbar.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _loginController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    try {
      final login = _loginController.text.trim();
      final pass = _passwordController.text.trim();

      final uid = await AuthService().login(login, pass);
      if (uid == null || uid.isEmpty) {
        throw Exception('Неверный логин или пароль!');
      }

      final user = await AuthService().fetchUser(uid);
      if (user == null) throw Exception('Пользователь не найден');

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('uid', uid);
      await setLoggedIn(true);
      Provider.of<UserProvider>(context, listen: false).setUser(user);

      try {
        await PushService.instance.login(uid);
      } catch (e) {
        debugPrint('Ошибка регистрации пушей: $e');
      }

      try {
        PushService.syncDevice();
      } catch (e) {
        debugPrint('Ошибка синхронизации устройства: $e');
      }

      if (!mounted) return;
      _loginController.clear();
      _passwordController.clear();

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainScreen()),
      );
    } catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(msg)));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardColor = theme.cardColor;
    final accent = theme.primaryColor;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.white;
    final hintColor =
        theme.textTheme.bodyMedium?.color?.withOpacity(0.65) ?? Colors.white54;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Логотип / Картинка
                Image.asset(
                  'assets/images/logo_gig.jpg',
                  width: 130,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 32),
                // Поле для логина
                TextField(
                  controller: _loginController,
                  decoration: InputDecoration(
                    hintText: 'Логин',
                    filled: true,
                    fillColor: cardColor,
                    hintStyle: TextStyle(color: hintColor),
                    prefixIcon: Icon(Icons.person_outline, color: hintColor),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  style: TextStyle(color: textColor),
                ),
                const SizedBox(height: 18),
                // Поле для пароля
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    hintText: 'Пароль',
                    filled: true,
                    fillColor: cardColor,
                    hintStyle: TextStyle(color: hintColor),
                    prefixIcon: Icon(Icons.lock_outline, color: hintColor),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  style: TextStyle(color: textColor),
                ),
                const SizedBox(height: 30),
                // Кнопка "Войти"
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleLogin,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: accent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Войти',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
