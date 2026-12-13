import 'package:breaking_news/core/trust/source_trust.dart';
import 'package:breaking_news/shared/models/article.dart';

/// Cross-source corroboration: the same story published by several
/// independent outlets is stronger than a single-source story.
///
/// Clustering is deliberately conservative: normalized Arabic/English
/// title token overlap within a 12-hour window. Same-outlet duplicates
/// never count as confirmation.
class Corroboration {
  const Corroboration._();

  static const Duration window = Duration(hours: 12);

  static const Set<String> _stopwords = {
    'في',
    'من',
    'إلى',
    'الى',
    'على',
    'عن',
    'أن',
    'ان',
    'ما',
    'لا',
    'لم',
    'لن',
    'هو',
    'هي',
    'مع',
    'بعد',
    'قبل',
    'عند',
    'لدى',
    'بين',
    'غير',
    'أي',
    'اي',
    'كل',
    'ذو',
    'ذات',
    'نحو',
    'أمام',
    'خلف',
    'ضد',
    'the',
    'a',
    'an',
    'in',
    'on',
    'of',
    'to',
    'for',
    'and',
    'or',
    'is',
    'are',
    'at',
    'by',
    'with',
    'from',
    'as',
    'it',
    'its',
    'be',
    'has',
  };

  /// Normalizes a headline for comparison: strips diacritics and
  /// punctuation, folds ة/ه, ي/ى, إ/ا variants, lowercases Latin.
  static String normalizeTitle(String title) {
    var text = title.toLowerCase();
    text = text.replaceAll(RegExp(r'[ً-ٰٟ]'), ''); // diacritics
    text = text.replaceAll('ـ', ''); // tatweel
    text = text
        .replaceAll(RegExp(r'[إأآ]'), 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي');
    text = text.replaceAll(RegExp(r'[^\p{L}\p{N}\s]', unicode: true), ' ');
    return text.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static Set<String> titleTokens(String title) {
    return normalizeTitle(title)
        .split(' ')
        .where((token) => token.length > 1 && !_stopwords.contains(token))
        .toSet();
  }

  /// Containment similarity: shared tokens over the smaller headline.
  static double titleSimilarity(String a, String b) {
    final tokensA = titleTokens(a);
    final tokensB = titleTokens(b);
    if (tokensA.isEmpty || tokensB.isEmpty) return 0;
    final shared = tokensA.intersection(tokensB).length;
    final smaller =
        tokensA.length < tokensB.length ? tokensA.length : tokensB.length;
    return shared / smaller;
  }

  static bool isSameStory(Article a, Article b) {
    final titleA = a.title ?? '';
    final titleB = b.title ?? '';
    if (titleA.trim().isEmpty || titleB.trim().isEmpty) return false;
    final dateA = a.publishedAt;
    final dateB = b.publishedAt;
    if (dateA != null && dateB != null) {
      if (dateA.difference(dateB).abs() > window) return false;
    }
    if (normalizeTitle(titleA) == normalizeTitle(titleB)) return true;
    // Different numbers (prices, scores, counts) = different update.
    Set<String> numbers(String title) =>
        RegExp(r'\d+').allMatches(title).map((m) => m.group(0)!).toSet();
    final numbersA = numbers(titleA);
    final numbersB = numbers(titleB);
    if (numbersA.isNotEmpty &&
        numbersB.isNotEmpty &&
        numbersA.join(',') != numbersB.join(',')) {
      return false;
    }
    final tokensA = titleTokens(titleA);
    final tokensB = titleTokens(titleB);
    final shared = tokensA.intersection(tokensB).length;
    // Require real overlap: at least 3 shared meaningful tokens and
    // at least 55% of the shorter headline.
    return shared >= 3 && titleSimilarity(titleA, titleB) >= 0.55;
  }

  static String _sourceKey(Article article) =>
      (article.source?.name ?? '').trim().toLowerCase();

  /// Annotates a merged pool: dedupes same-story copies keeping the
  /// freshest representative, records how many distinct outlets
  /// published the story and who they are. [mutedSources] (lowercase
  /// names) are excluded entirely and never count.
  static List<Article> annotate(
    List<Article> pool, {
    Set<String> mutedSources = const {},
  }) {
    final visible = pool
        .where((a) => !mutedSources.contains(_sourceKey(a)))
        .where((a) => (a.title?.trim().isNotEmpty ?? false))
        .toList()
      ..sort((a, b) {
        final aDate = a.publishedAt;
        final bDate = b.publishedAt;
        if (aDate == null && bDate == null) return 0;
        if (aDate == null) return 1;
        if (bDate == null) return -1;
        return bDate.compareTo(aDate);
      });

    final clusters = <List<Article>>[];
    for (final article in visible) {
      var placed = false;
      for (final cluster in clusters) {
        if (isSameStory(cluster.first, article)) {
          cluster.add(article);
          placed = true;
          break;
        }
      }
      if (!placed) clusters.add([article]);
    }

    return clusters.map((cluster) {
      final representative = cluster.first;
      final bySource = <String, Article>{};
      for (final article in cluster) {
        final key = _sourceKey(article);
        if (key.isEmpty) continue;
        bySource.putIfAbsent(key, () => article);
      }
      final others = bySource.values
          .where((a) => _sourceKey(a) != _sourceKey(representative))
          .map(
            (a) => CorroboratingSource(
              name: a.source?.name?.trim() ?? '',
              title: a.title?.trim() ?? '',
              url: a.url,
              publishedAt: a.publishedAt,
            ),
          )
          .toList();
      final count = bySource.isEmpty ? 1 : bySource.length;
      // Prefer a copy with an image as the visible representative.
      final withImage = cluster.firstWhere(
        (a) => a.hasImage,
        orElse: () => representative,
      );
      return withImage.copyWith(
        corroborationCount: count,
        corroboratingSources: others,
      );
    }).toList();
  }

  /// Breaking-bar eligibility: corroborated by ≥2 outlets, or a
  /// single agency/wire story. Single-source stories stay in the
  /// feed with the unconfirmed badge instead.
  static bool isBreakingEligible(Article article) {
    if (article.corroborationCount >= 2) return true;
    return SourceTrust.isOfficialTier(article.source?.name);
  }

  static Article? pickBreaking(List<Article> articles) {
    for (final article in articles) {
      if (isBreakingEligible(article)) return article;
    }
    return null;
  }

  /// «اتأكد بنفسك»: matches a user-pasted claim against loaded
  /// coverage. Returns matching articles from distinct outlets,
  /// best similarity first. Empty means no trusted source in the
  /// pool published it — never proof that the claim is false.
  static List<Article> matchClaim(String claim, List<Article> pool) {
    final claimTokens = titleTokens(claim);
    if (claimTokens.length < 2) return const [];
    final scored = <(double, Article)>[];
    for (final article in pool) {
      final title = article.title ?? '';
      if (title.trim().isEmpty) continue;
      final tokens = titleTokens(title);
      final shared = claimTokens.intersection(tokens).length;
      if (shared < 2) continue;
      final similarity = shared /
          (claimTokens.length < tokens.length
              ? claimTokens.length
              : tokens.length);
      if (similarity >= 0.4) scored.add((similarity, article));
    }
    scored.sort((a, b) => b.$1.compareTo(a.$1));
    final seenSources = <String>{};
    final result = <Article>[];
    for (final (_, article) in scored) {
      final key = _sourceKey(article);
      if (key.isNotEmpty && !seenSources.add(key)) continue;
      result.add(article);
    }
    return result;
  }
}
