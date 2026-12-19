import 'package:breaking_news/shared/components/dlwaqti_icon.dart';
import 'package:breaking_news/shared/models/article.dart';
import 'package:breaking_news/shared/styles/dlwaqti_colors.dart';
import 'package:flutter/material.dart';

/// Identity share card: the article headline on the app's own
/// cream/teal/amber identity, rendered off-screen to a PNG and
/// shared as an image (with the article + landing links as text).
class DlwaqtiShareCard extends StatelessWidget {
  const DlwaqtiShareCard({super.key, required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) {
    final title = article.title?.trim() ?? '';
    final source = article.source?.name?.trim() ?? '';
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        width: 540,
        padding: const EdgeInsets.fromLTRB(36, 36, 36, 30),
        decoration: const BoxDecoration(
          color: DlwaqtiColors.lightBackground,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const DlwaqtiIconBadge(
                  icon: Icons.newspaper_rounded,
                  size: 44,
                ),
                const SizedBox(width: 12),
                const Text(
                  'أخبار دلوقتي',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: DlwaqtiColors.lightInk,
                  ),
                ),
                const Spacer(),
                Container(
                  width: 54,
                  height: 6,
                  decoration: BoxDecoration(
                    color: DlwaqtiColors.amber,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 26),
            Text(
              title,
              maxLines: 5,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 34,
                height: 1.45,
                fontWeight: FontWeight.w900,
                color: DlwaqtiColors.lightInk,
              ),
            ),
            if (source.isNotEmpty) ...[
              const SizedBox(height: 18),
              Text(
                'المصدر: $source',
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: DlwaqtiColors.lightPrimary,
                ),
              ),
            ],
            const SizedBox(height: 26),
            const Text(
              'أخبار مصر أولًا.. ومصدرها قدامك',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: DlwaqtiColors.lightMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
