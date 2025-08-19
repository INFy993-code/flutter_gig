import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:html_unescape/html_unescape.dart';

// Эндпоинты для табов
const endpoints = {
  'rnkb': 'https://crimeastar.net/wp-json/wp/v2/pages/9629',
  'payberry': 'https://crimeastar.net/wp-json/wp/v2/pages/9756',
};

class InstructionScreen extends StatefulWidget {
  const InstructionScreen({super.key});

  @override
  State<InstructionScreen> createState() => _InstructionScreenState();
}

class _InstructionScreenState extends State<InstructionScreen> {
  int _tabIndex = 0;
  bool _loading = false;
  String? _error;
  List<_Block> _blocks = [];

  @override
  void initState() {
    super.initState();
    _loadContent();
  }

  void _loadContent() async {
    setState(() {
      _loading = true;
      _error = null;
      _blocks = [];
    });
    try {
      final key = _tabIndex == 0 ? 'rnkb' : 'payberry';
      final url = endpoints[key]!;
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final html = data['content']['rendered'] as String? ?? '';
        setState(() {
          _blocks = _parseBlocks(html);
        });
      } else {
        setState(() {
          _error = 'Ошибка загрузки (${response.statusCode})';
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Ошибка: $e';
      });
    }
    setState(() {
      _loading = false;
    });
  }

  void _onTabChange(int index) {
    if (_tabIndex != index) {
      setState(() {
        _tabIndex = index;
        _error = null;
        _blocks = [];
      });
      _loadContent();
    }
  }

  // Основной парсер блоков
  List<_Block> _parseBlocks(String html) {
    final unescape = HtmlUnescape();
    final List<_Block> blocks = [];
    final exp = RegExp(r'(<img[^>]*src="([^"]+)"[^>]*>)', caseSensitive: false);
    int lastEnd = 0;
    for (final match in exp.allMatches(html)) {
      if (match.start > lastEnd) {
        final text = html.substring(lastEnd, match.start);
        blocks.addAll(_parseTextWithLists(text, unescape));
      }
      final imgUrl = match.group(2);
      if (imgUrl != null) {
        blocks.add(_Block.image(imgUrl));
      }
      lastEnd = match.end;
    }
    if (lastEnd < html.length) {
      final text = html.substring(lastEnd);
      blocks.addAll(_parseTextWithLists(text, unescape));
    }
    return blocks;
  }

  // Парсим текст: поддержка переносов, списков и декодирования
  List<_Block> _parseTextWithLists(String html, HtmlUnescape unescape) {
    final List<_Block> blocks = [];

    // <br>, </p>, </div>, </li>, </ul>, </ol> -> \n
    String cleaned = html
        .replaceAll(
          RegExp(
            r'(<br\s*/?>|</p>|</div>|</li>|</ul>|</ol>)',
            caseSensitive: false,
          ),
          '\n',
        )
        .replaceAll(RegExp(r'&nbsp;'), ' ');

    // <li>...</li>
    final liExp = RegExp(
      r'<li[^>]*>(.*?)</li>',
      caseSensitive: false,
      dotAll: true,
    );
    final matches = liExp.allMatches(cleaned);

    int lastEnd = 0;
    for (final match in matches) {
      // Текст до <li>
      if (match.start > lastEnd) {
        final before = cleaned.substring(lastEnd, match.start);
        final cleanBefore = _stripHtmlTags(before);
        if (cleanBefore.trim().isNotEmpty) {
          blocks.add(_Block.text(unescape.convert(cleanBefore)));
        }
      }
      // Сам пункт списка
      final item = _stripHtmlTags(match.group(1) ?? '');
      blocks.add(_Block.listItem(unescape.convert(item.trim())));
      lastEnd = match.end;
    }
    // Остаток текста после последнего <li>
    if (lastEnd < cleaned.length) {
      final after = cleaned.substring(lastEnd);
      final cleanAfter = _stripHtmlTags(after);
      if (cleanAfter.trim().isNotEmpty) {
        blocks.add(_Block.text(unescape.convert(cleanAfter)));
      }
    }
    return blocks;
  }

  static String _stripHtmlTags(String htmlText) {
    return htmlText
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('\n\n', '\n')
        .replaceAll('&nbsp;', ' ')
        .trim();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Инструкция по оплате'),
        backgroundColor: theme.scaffoldBackgroundColor,
        foregroundColor: theme.appBarTheme.foregroundColor,
        elevation: 0.8,
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                _TabButton(
                  selected: _tabIndex == 0,
                  text: 'РНКБ',
                  onTap: () => _onTabChange(0),
                  color: theme.primaryColor,
                  selectedTextColor: isDark ? Colors.black : Colors.white,
                ),
                const SizedBox(width: 10),
                _TabButton(
                  selected: _tabIndex == 1,
                  text: 'Payberry',
                  onTap: () => _onTabChange(1),
                  color: theme.primaryColor,
                  selectedTextColor: isDark ? Colors.black : Colors.white,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: _loading
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(color: theme.primaryColor),
                          const SizedBox(height: 16),
                          Text(
                            _tabIndex == 0
                                ? 'Загружаем инструкцию РНКБ...'
                                : 'Загружаем инструкцию Payberry...',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.textTheme.bodyMedium?.color
                                  ?.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    )
                  : _error != null
                  ? Center(
                      child: Text(
                        _error!,
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontSize: 16,
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: _blocks.map((b) {
                          if (b.type == _BlockType.image) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Image.network(
                                  b.value,
                                  width: double.infinity,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            );
                          }
                          if (b.type == _BlockType.listItem) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 4,
                                horizontal: 2,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "• ",
                                    style: TextStyle(
                                      color: theme.primaryColor,
                                      fontSize: 16,
                                      height: 1.4,
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      b.value,
                                      style: theme.textTheme.bodyLarge
                                          ?.copyWith(height: 1.4),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }
                          // Обычный текст
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Text(
                              b.value,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                height: 1.4,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// Типы блоков для рендера
enum _BlockType { text, image, listItem }

class _Block {
  final _BlockType type;
  final String value;
  _Block.text(this.value) : type = _BlockType.text;
  _Block.image(this.value) : type = _BlockType.image;
  _Block.listItem(this.value) : type = _BlockType.listItem;
}

// Кнопка таба
class _TabButton extends StatelessWidget {
  final bool selected;
  final String text;
  final VoidCallback onTap;
  final Color? color;
  final Color? selectedTextColor;

  const _TabButton({
    required this.selected,
    required this.text,
    required this.onTap,
    this.color,
    this.selectedTextColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 170),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? color ?? theme.primaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected
                  ? color ?? theme.primaryColor
                  : theme.primaryColor.withOpacity(0.25),
              width: 2,
            ),
          ),
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                color: selected
                    ? selectedTextColor ?? Colors.white
                    : theme.textTheme.bodyMedium?.color?.withOpacity(0.7),
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
