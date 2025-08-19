import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';

import '../models/news.dart';
import '../services/helpers/html_decode_helper.dart';

class NewsDetailScreen extends StatelessWidget {
  final NewsItem newsItem;

  const NewsDetailScreen({super.key, required this.newsItem});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardColor = theme.cardColor;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.white;
    final accent = theme.primaryColor;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          decodeHtml(newsItem.title),
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
        centerTitle: true,
        backgroundColor: cardColor,
        foregroundColor: textColor,
        elevation: 0.8,
      ),
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (newsItem.imageUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.network(
                  newsItem.imageUrl!,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(height: 18),
            Html(
              data: newsItem.content,
              style: {
                "body": Style(
                  color: textColor,
                  fontSize: FontSize(16),
                  lineHeight: LineHeight(1.4),
                  margin: Margins.zero,
                  padding: HtmlPaddings.zero,
                  backgroundColor: theme.scaffoldBackgroundColor,
                ),
                "img": Style(
                  alignment: Alignment.center,
                  display: Display.block,
                  margin: Margins.symmetric(vertical: 10),
                ),
                "b": Style(fontWeight: FontWeight.bold),
                "strong": Style(fontWeight: FontWeight.bold),
                "i": Style(fontStyle: FontStyle.italic),
                "a": Style(
                  color: accent,
                  textDecoration: TextDecoration.underline,
                ),
              },
              extensions: [
                TagExtension(
                  tagsToExtend: {"img"},
                  builder: (context) {
                    final src = context.attributes['src'];
                    if (src == null) return const SizedBox.shrink();
                    return Center(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.network(src),
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
