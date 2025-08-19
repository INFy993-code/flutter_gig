// lib/widgets/settings/theme_selector.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/theme_provider.dart';

class ThemeSelector extends StatelessWidget {
  const ThemeSelector({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final currentThemeMode = context.watch<ThemeProvider>().themeMode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Цветовая схема',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 140,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 1),
            children: [
              _ThemeTile(
                mode: ThemeMode.system,
                title: 'Системная',
                selectedMode: currentThemeMode,
                isDark: isDark,
              ),
              const SizedBox(width: 16),
              _ThemeTile(
                mode: ThemeMode.light,
                title: 'Светлая',
                selectedMode: currentThemeMode,
                isDark: isDark,
              ),
              const SizedBox(width: 16),
              _ThemeTile(
                mode: ThemeMode.dark,
                title: 'Темная',
                selectedMode: currentThemeMode,
                isDark: isDark,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ThemeTile extends StatelessWidget {
  final ThemeMode mode;
  final String title;
  final ThemeMode selectedMode;
  final bool isDark;

  const _ThemeTile({
    required this.mode,
    required this.title,
    required this.selectedMode,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = selectedMode == mode;

    return GestureDetector(
      onTap: () =>
          Provider.of<ThemeProvider>(context, listen: false).setTheme(mode),
      child: SizedBox(
        width: 100,
        child: Column(
          children: [
            // Preview карточка
            Container(
              width: 100,
              height: 100,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF007AFF)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(17),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Preview темы
                    _buildThemePreview(mode),

                    // Галочка
                    if (isSelected)
                      Positioned(
                        right: 6,
                        bottom: 6,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: const Color(0xFF007AFF),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Название
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isDark
                    ? (isSelected ? Colors.white : Colors.white70)
                    : (isSelected ? Colors.black : Colors.black54),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemePreview(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              // Светлая половина
              Positioned.fill(
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color.fromARGB(255, 245, 248, 255),
                        Color.fromARGB(255, 190, 210, 240),
                        Color.fromARGB(255, 135, 175, 230),
                      ],
                      stops: [0.0, 0.5, 1.0],
                    ),
                  ),
                ),
              ),
              // Темная половина
              Positioned.fill(
                child: ClipPath(
                  clipper: _DiagonalClipper(),
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color.fromARGB(255, 30, 71, 121),
                          Color.fromARGB(255, 42, 69, 104),
                          Color.fromARGB(255, 11, 26, 46),
                        ],
                        stops: [0.0, 0.6, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );

      case ThemeMode.light:
        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.fromARGB(255, 245, 248, 255),
                Color.fromARGB(255, 190, 210, 240),
                Color.fromARGB(255, 135, 175, 230),
              ],
              stops: [0.0, 0.5, 1.0],
            ),
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
        );

      case ThemeMode.dark:
        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.fromARGB(255, 30, 71, 121),
                Color.fromARGB(255, 42, 69, 104),
                Color.fromARGB(255, 11, 26, 46),
              ],
              stops: [0.0, 0.5, 1.0],
            ),
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
        );
    }
  }
}

// Кастомный clipper для диагонального разделения
class _DiagonalClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(0, size.height);
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
