import 'package:flutter/material.dart';
import '../models/news.dart';
import '../services/helpers/html_decode_helper.dart';
import '../screens/news_details_screen.dart';

class NewsCard extends StatelessWidget {
  final NewsItem item;
  final bool isPromo;
  const NewsCard({super.key, required this.item, this.isPromo = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Цвет карточки: promo — фирменный, обычная — из темы
    final cardColor = isPromo
        ? (theme.brightness == Brightness.dark
              ? const Color(0xFF383368)
              : const Color(0xFF8566C6)) // глубокий фиолетовый
        : theme.cardColor;

    final titleColor = isPromo
        ? Colors.white
        : theme.textTheme.titleMedium?.color ?? Colors.black87;

    final contentColor = isPromo
        ? Colors.white.withOpacity(0.94)
        : (theme.textTheme.bodyMedium?.color?.withOpacity(0.85) ??
              Colors.black54);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: isPromo ? 5 : 2,
      color: cardColor,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NewsDetailScreen(newsItem: item),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.imageUrl != null)
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(14),
                ),
                child: Image.network(
                  item.imageUrl!,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    decodeHtmlWithEmoji(item.title),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: isPromo ? 18 : 15,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    decodeHtmlWithEmoji(item.content),
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: contentColor,
                      fontSize: 14.5,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
