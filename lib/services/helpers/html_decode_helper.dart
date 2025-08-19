import 'package:flutter_html/flutter_html.dart';
import 'package:flutter/material.dart';

class HtmlContent extends StatelessWidget {
  final String html;
  final int? maxLines;
  final double? fontSize;
  final Color? color;
  final bool hideImages;

  const HtmlContent({
    super.key,
    required this.html,
    this.maxLines,
    this.fontSize,
    this.color,
    this.hideImages = false,
  });

  @override
  Widget build(BuildContext context) {
    return Html(
      data: html,
      style: {
        "body": Style(
          color: color ?? Colors.white.withOpacity(0.85),
          fontSize: FontSize(fontSize ?? 15),
          margin: Margins.zero,
          padding: HtmlPaddings.zero,
          maxLines: maxLines,
          textOverflow: maxLines != null ? TextOverflow.ellipsis : null,
        ),
        "img": hideImages
            ? Style(display: Display.none) // <-- скрываем картинки
            : Style(
                margin: Margins.symmetric(vertical: 10),
                //borderRadius: BorderRadius.circular(14),
              ),
      },
    );
  }
}

// --- Хэлпер для заголовков ---
String decodeHtml(String htmlText) {
  // Можно вынести в отдельный файл, если используешь в нескольких местах
  var text = htmlText
      .replaceAll('&#8220;', '"')
      .replaceAll('&#8221;', '"')
      .replaceAll('&#8211;', '–')
      .replaceAll('&#8212;', '—')
      .replaceAll('&#8243;', '"')
      .replaceAll('&quot;', '"')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&');
  text = text.replaceAllMapped(RegExp(r'&#x([0-9A-Fa-f]+);'), (match) {
    final code = int.tryParse(match.group(1) ?? '', radix: 16);
    return code != null ? String.fromCharCode(code) : match.group(0)!;
  });
  text = text.replaceAllMapped(RegExp(r'&#(\d+);'), (match) {
    final code = int.tryParse(match.group(1) ?? '');
    return code != null ? String.fromCharCode(code) : match.group(0)!;
  });
  return text;
}

String decodeHtmlWithEmoji(String text) {
  text = text.replaceAllMapped(RegExp(r'&#x([0-9A-Fa-f]+);?'), (match) {
    final code = int.tryParse(match.group(1)!, radix: 16);
    return code != null
        ? String.fromCharCodes(_emojiToRunes(code))
        : match.group(0)!;
  });
  text = text.replaceAllMapped(RegExp(r'&#(\d+);?'), (match) {
    final code = int.tryParse(match.group(1)!);
    return code != null
        ? String.fromCharCodes(_emojiToRunes(code))
        : match.group(0)!;
  });
  // Базовые html-entities (можешь добавить любые другие при необходимости)
  text = text
      .replaceAll('&#8220;', '"')
      .replaceAll('&#8221;', '"')
      .replaceAll('&#8211;', '–')
      .replaceAll('&#8212;', '—')
      .replaceAll('&#8243;', '"')
      .replaceAll('&quot;', '"')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&');
  text = text.replaceAll(RegExp(r'<[^>]*>'), '').trim();
  return text;
}

// Этот метод делает суррогатные пары для emoji:
List<int> _emojiToRunes(int codePoint) {
  if (codePoint <= 0xFFFF) {
    return [codePoint];
  } else {
    // Для emoji выше 0xFFFF
    codePoint -= 0x10000;
    final leadSurrogate = 0xD800 + (codePoint >> 10);
    final trailSurrogate = 0xDC00 + (codePoint & 0x3FF);
    return [leadSurrogate, trailSurrogate];
  }
}
