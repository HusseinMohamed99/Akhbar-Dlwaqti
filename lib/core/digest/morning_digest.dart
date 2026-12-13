import 'package:breaking_news/shared/models/article.dart';

/// «صباحك في دقيقة»: top corroborated stories since yesterday
/// evening, generated on-device from loaded sources only.
class MorningDigest {
  const MorningDigest._();

  /// Stories published from yesterday 18:00 local time onwards,
  /// corroborated by ≥2 outlets first, newest first, max [limit].
  /// If fewer than [limit] are corroborated, the rest are the
  /// newest single-source stories (still labeled as such in UI).
  static List<Article> pick(
    List<Article> pool, {
    required DateTime now,
    int limit = 5,
  }) {
    final since = DateTime(now.year, now.month, now.day - 1, 18);
    final seen = <String>{};
    final recent = pool.where((article) {
      final at = article.publishedAt;
      if (at == null || at.toLocal().isBefore(since)) return false;
      return seen.add(article.bookmarkKey);
    }).toList()
      ..sort((a, b) {
        final corroboration =
            b.corroborationCount.compareTo(a.corroborationCount);
        if (corroboration != 0) return corroboration;
        return (b.publishedAt ?? DateTime(0))
            .compareTo(a.publishedAt ?? DateTime(0));
      });
    return recent.take(limit).toList();
  }

  /// Morning window for the once-a-day digest notification:
  /// 07:00–11:00 local, respecting quiet hours (which end at 07:00
  /// by default) and only once per calendar day.
  static bool shouldNotify({
    required DateTime now,
    required String? lastDigestDate,
    required bool enabled,
    required bool isQuiet,
  }) {
    if (!enabled || isQuiet) return false;
    if (now.hour < 7 || now.hour >= 11) return false;
    final today = '${now.year}-${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
    return lastDigestDate != today;
  }

  static String dateKey(DateTime now) =>
      '${now.year}-${now.month.toString().padLeft(2, '0')}-'
      '${now.day.toString().padLeft(2, '0')}';
}
