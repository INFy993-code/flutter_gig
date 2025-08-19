import 'package:flutter/material.dart';
import '../services/news_service.dart';
import '../models/news.dart';
import 'news_card.dart';

class NewsBlock extends StatelessWidget {
  const NewsBlock({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final titleColor = theme.textTheme.titleLarge?.color ?? Colors.white;
    final subColor = theme.textTheme.bodyMedium?.color ?? Colors.white70;

    return FutureBuilder<Map<String, dynamic>>(
      future: NewsService.fetchNews(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Center(
              child: Text(
                'Ошибка загрузки новостей',
                style: TextStyle(color: subColor, fontSize: 16),
              ),
            ),
          );
        }
        final mainNews = snapshot.data?['mainNews'] as NewsItem?;
        final promo = snapshot.data?['promo'] as NewsItem?;
        final news = snapshot.data?['news'] as List<NewsItem>? ?? [];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 16, left: 2, right: 2),
              child: Text(
                'Новости | Акции',
                style: TextStyle(
                  color: titleColor,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.1,
                ),
              ),
            ),
            if (mainNews != null) NewsCard(item: mainNews),
            if (promo != null) NewsCard(item: promo, isPromo: true),
            ...news.map((item) => NewsCard(item: item)).toList(),
          ],
        );
      },
    );
  }
}
