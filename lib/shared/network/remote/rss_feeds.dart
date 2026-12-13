import 'package:breaking_news/shared/models/article.dart';
import 'package:breaking_news/shared/models/source_info.dart';
import 'package:dio/dio.dart';

/// Direct official RSS feeds, verified live on 2026-12-13.
///
/// Egypt: المصري اليوم (fresh items minutes old, title/link/description/
/// pubDate +0200, no image) and اليوم السابع politics section (20 items,
/// Arabic pubDate, CDATA titles). Arab World: سكاي نيوز عربية (fresh,
/// title/link/pubDate GMT), الجزيرة نت Arabic feed (fresh, category +
/// description), بي بي سي عربي (verified via feed analytics: ~100
/// posts/week, 100% 48h fetch success), اليوم السابع Arab section.
/// مصراوي / الأهرام: no official feed verified live, so they are not wired.
class RssFeedDefinition {
  const RssFeedDefinition({
    required this.id,
    required this.sourceName,
    required this.url,
    required this.section,
  });

  final String id;
  final String sourceName;
  final String url;

  /// 'egypt' or 'arabWorld'.
  final String section;

  SourceInfo get sourceInfo => SourceInfo(
        id: 'rss:$id',
        name: sourceName,
        url: url,
        language: 'ar',
      );
}

class RssFeeds {
  const RssFeeds._();

  static const List<RssFeedDefinition> egypt = [
    RssFeedDefinition(
      id: 'almasryalyoum',
      sourceName: 'المصري اليوم',
      url: 'https://www.almasryalyoum.com/rss/rssfeed',
      section: 'egypt',
    ),
    RssFeedDefinition(
      id: 'youm7-politics',
      sourceName: 'اليوم السابع',
      url: 'https://www.youm7.com/rss/SectionRss?SectionID=319',
      section: 'egypt',
    ),
  ];

  static const List<RssFeedDefinition> arabWorld = [
    RssFeedDefinition(
      id: 'skynewsarabia',
      sourceName: 'سكاي نيوز عربية',
      url: 'https://www.skynewsarabia.com/rss.xml',
      section: 'arabWorld',
    ),
    RssFeedDefinition(
      id: 'aljazeera-net',
      sourceName: 'الجزيرة نت',
      url: 'https://www.aljazeera.net/aljazeerarss/'
          'a7c186be-1baa-4bd4-9d80-a84db769f779/'
          '73d0e1b4-532f-45ef-b135-bfdff8b8cab9',
      section: 'arabWorld',
    ),
    RssFeedDefinition(
      id: 'bbc-arabic',
      sourceName: 'بي بي سي عربي',
      url: 'https://feeds.bbci.co.uk/arabic/rss.xml',
      section: 'arabWorld',
    ),
    RssFeedDefinition(
      id: 'youm7-arab',
      sourceName: 'اليوم السابع',
      url: 'https://www.youm7.com/rss/SectionRss?SectionID=88',
      section: 'arabWorld',
    ),
  ];

  /// Section feeds verified live 2026-12-13 (20 fresh items each, same
  /// day): اليوم السابع «صحة وطب» (SectionID=245) and «أخبار الرياضة»
  /// (SectionID=298). They feed the صحة/رياضة chips directly — NewsAPI
  /// keyword search alone starved صحة to 2 week-old headlines (2.5.4).
  static const List<RssFeedDefinition> health = [
    RssFeedDefinition(
      id: 'youm7-health',
      sourceName: 'اليوم السابع',
      url: 'https://www.youm7.com/rss/SectionRss?SectionID=245',
      section: 'egypt',
    ),
  ];

  static const List<RssFeedDefinition> sports = [
    RssFeedDefinition(
      id: 'youm7-sports',
      sourceName: 'اليوم السابع',
      url: 'https://www.youm7.com/rss/SectionRss?SectionID=298',
      section: 'egypt',
    ),
    // Second independent sports source (verified live 2026-12-13,
    // 100 fresh items): on the Mac emulator the single اليوم السابع
    // sports fetch kept failing cold (2.5.5/2.5.6) while health
    // passed warm, leaving رياضة with weeks-old NewsAPI items.
    // A different CDN means one blocked/slow host can't starve it.
    RssFeedDefinition(
      id: 'skynewsarabia-sports',
      sourceName: 'سكاي نيوز عربية',
      url: 'https://www.skynewsarabia.com/rss/sport.xml',
      section: 'egypt',
    ),
  ];

  static const List<RssFeedDefinition> all = [
    ...egypt,
    ...arabWorld,
    ...health,
    ...sports,
  ];

  static RssFeedDefinition? bySourceInfoId(String id) {
    for (final feed in all) {
      if ('rss:${feed.id}' == id) return feed;
    }
    return null;
  }
}

/// Tolerant hand-rolled RSS 2.0 / Atom parser (no new packages).
/// Handles CDATA, HTML entities, media:content / media:thumbnail /
/// enclosure images, RFC-822 dates, ISO dates, and the Arabic date
/// format used by اليوم السابع («الأحد، 13 ديسمبر 2026 06:00 ص»).
class RssParser {
  const RssParser._();

  static List<Article> parse(
    String xml, {
    required String sourceName,
    required String sourceId,
  }) {
    final articles = <Article>[];
    final itemPattern = RegExp(
      r'<(item|entry)(?:\s[^>]*)?>(.*?)</\1>',
      dotAll: true,
      caseSensitive: false,
    );
    for (final match in itemPattern.allMatches(xml)) {
      final block = match.group(2) ?? '';
      final title = _cleanText(_tag(block, 'title'));
      if (title.isEmpty) continue;
      final link = _cleanText(_tag(block, 'link')).isNotEmpty
          ? _cleanText(_tag(block, 'link'))
          : _atomLink(block);
      final description = _cleanText(_tag(block, 'description'));
      final summary = _cleanText(_tag(block, 'summary'));
      final encoded = _cleanText(_tag(block, 'content:encoded'));
      final content = _cleanText(_tag(block, 'content'));
      final dateText = _cleanText(_tag(block, 'pubDate')).isNotEmpty
          ? _cleanText(_tag(block, 'pubDate'))
          : _cleanText(_tag(block, 'published')).isNotEmpty
              ? _cleanText(_tag(block, 'published'))
              : _cleanText(_tag(block, 'updated'));
      articles.add(
        Article(
          source: Source(id: sourceId, name: sourceName),
          author: _cleanText(_tag(block, 'author')).isEmpty
              ? null
              : _cleanText(_tag(block, 'author')),
          title: title,
          description: description.isNotEmpty
              ? description
              : (summary.isNotEmpty ? summary : null),
          url: link.isEmpty ? null : link,
          urlToImage: _imageUrl(block, link),
          publishedAt: parseFeedDate(dateText),
          content: encoded.isNotEmpty
              ? encoded
              : (content.isNotEmpty ? content : null),
        ),
      );
    }
    return articles;
  }

  static String _tag(String block, String name) {
    final pattern = RegExp(
      '<$name(?:\\s[^>]*)?>(.*?)</$name>',
      dotAll: true,
      caseSensitive: false,
    );
    return pattern.firstMatch(block)?.group(1) ?? '';
  }

  static String _atomLink(String block) {
    final pattern = RegExp(
      r'''<link[^>]*href=["']([^"']+)["']''',
      caseSensitive: false,
    );
    return pattern.firstMatch(block)?.group(1)?.trim() ?? '';
  }

  /// Extracts the best article image from an item block.
  ///
  /// Live-feed audit (2026-12-13): اليوم السابع and Sky News Arabia put
  /// the image in `<enclosure>` (Sky's is a tiny 95x53 thumbnail), BBC
  /// Arabic in `<media:thumbnail width="240">`, while المصري اليوم and
  /// الجزيرة نت ship no image at all in their feeds. Other feeds use
  /// media:content (possibly several sizes), itunes:image, or an
  /// `<img>` inside description/content:encoded. All are collected,
  /// the largest usable https URL wins, protocol-relative and
  /// site-relative URLs are resolved, and http is upgraded to https
  /// (Android blocks cleartext image loads by default).
  static String? _imageUrl(String block, String articleLink) {
    // (url, widthScore, priority) — higher width wins, then priority.
    final candidates = <(String, int, int)>[];

    void add(String? raw, int width, int priority) {
      final url = _normalizeImageUrl(raw, articleLink);
      if (url != null) candidates.add((url, width, priority));
    }

    int attrInt(String tag, String name) {
      final match = RegExp(
        '$name=["\'](\\d+)["\']',
        caseSensitive: false,
      ).firstMatch(tag);
      return int.tryParse(match?.group(1) ?? '') ?? 0;
    }

    String? attr(String tag, String name) {
      return RegExp(
        '$name=["\']([^"\']+)["\']',
        caseSensitive: false,
      ).firstMatch(tag)?.group(1);
    }

    bool isImageTag(String tag) {
      final type = (attr(tag, 'type') ?? '').toLowerCase();
      final medium = (attr(tag, 'medium') ?? '').toLowerCase();
      if (medium.isNotEmpty && medium != 'image') return false;
      if (type.isNotEmpty && !type.startsWith('image')) return false;
      return true;
    }

    for (final tagName in ['media:content', 'media:thumbnail']) {
      for (final match in RegExp(
        '<$tagName\\b[^>]*>',
        caseSensitive: false,
      ).allMatches(block)) {
        final tag = match.group(0)!;
        if (!isImageTag(tag)) continue;
        final width = attrInt(tag, 'width');
        if (width > 0 && width <= 2) continue; // tracking pixel
        add(attr(tag, 'url'), width, tagName == 'media:content' ? 50 : 30);
      }
    }

    for (final match in RegExp(
      r'<enclosure\b[^>]*>',
      caseSensitive: false,
    ).allMatches(block)) {
      final tag = match.group(0)!;
      if (!isImageTag(tag)) continue;
      add(attr(tag, 'url'), attrInt(tag, 'width'), 40);
    }

    for (final match in RegExp(
      r'<itunes:image\b[^>]*>',
      caseSensitive: false,
    ).allMatches(block)) {
      add(attr(match.group(0)!, 'href'), 0, 20);
    }

    // <image><url>…</url></image> inside an item (rare).
    final imageBlock = _tag(block, 'image');
    if (imageBlock.isNotEmpty) {
      add(_cleanText(_tag(imageBlock, 'url')), 0, 10);
    }

    // og:image meta embedded in content, raw or entity-escaped.
    for (final match in RegExp(
      r'''(?:<meta|&lt;meta)[^>]*?(?:property|name)=["']og:image["'][^>]*?content=["']([^"']+)["']''',
      caseSensitive: false,
    ).allMatches(block)) {
      add(match.group(1), 0, 15);
    }

    // <img> in description / content:encoded, raw or entity-escaped,
    // with src, data-src, or a srcset (largest width descriptor wins).
    for (final match in RegExp(
      r'(?:<img|&lt;img)\b[^>]*?(?:>|&gt;)',
      caseSensitive: false,
      dotAll: true,
    ).allMatches(block)) {
      final tag = match.group(0)!;
      final width = attrInt(tag, 'width');
      if (width > 0 && width <= 2) continue;
      final srcset = attr(tag, 'srcset') ?? attr(tag, 'data-srcset');
      if (srcset != null && srcset.isNotEmpty) {
        var bestUrl = '';
        var bestWidth = 0;
        for (final part in srcset.split(',')) {
          final pieces = part.trim().split(RegExp(r'\s+'));
          if (pieces.isEmpty || pieces.first.isEmpty) continue;
          var w = 0;
          if (pieces.length > 1) {
            w = int.tryParse(pieces[1].replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
          }
          if (w >= bestWidth) {
            bestWidth = w;
            bestUrl = pieces.first;
          }
        }
        add(bestUrl, bestWidth, 25);
      }
      add(attr(tag, 'src') ?? attr(tag, 'data-src'), width, 25);
    }

    if (candidates.isEmpty) return null;
    candidates.sort((a, b) {
      final byWidth = b.$2.compareTo(a.$2);
      if (byWidth != 0) return byWidth;
      return b.$3.compareTo(a.$3);
    });
    return _upscaleKnownThumbnail(candidates.first.$1);
  }

  static String? _normalizeImageUrl(String? raw, String articleLink) {
    if (raw == null) return null;
    var url = _decodeEntities(raw.trim());
    if (url.isEmpty || url.startsWith('data:')) return null;
    if (url.startsWith('//')) url = 'https:$url';
    if (url.startsWith('http://')) {
      url = 'https://${url.substring('http://'.length)}';
    }
    if (url.startsWith('/')) {
      final base = Uri.tryParse(articleLink);
      if (base == null || base.host.isEmpty) return null;
      url = '${base.scheme}://${base.host}$url';
    }
    if (!url.startsWith('https://')) return null;
    final path = Uri.tryParse(url)?.path.toLowerCase() ?? '';
    // Flutter's network image cannot render SVG; skip it so a real
    // raster candidate (or the branded placeholder) is used instead.
    if (path.endsWith('.svg')) return null;
    return url;
  }

  /// Known thumbnail CDNs whose feed size is far too small for cards:
  /// Sky News Arabia enclosures are 95x53 and BBC thumbnails 240px.
  /// Both CDNs serve the same image at larger dimension segments
  /// (BBC verified live 2026-12-13; Sky's URL carries /width/height/).
  static String _upscaleKnownThumbnail(String url) {
    final bbc = RegExp(
      r'^(https://ichef\.bbci\.co\.uk/ace/(?:ws|standard)/)\d+(/.*)$',
    ).firstMatch(url);
    if (bbc != null) return '${bbc.group(1)}976${bbc.group(2)}';
    final sky = RegExp(
      r'^(https://images\.skynewsarabia\.com/images/v1/\d{4}/\d{1,2}/\d{1,2}/\d+)/\d+/\d+(/.*)$',
    ).firstMatch(url);
    if (sky != null) return '${sky.group(1)}/800/450${sky.group(2)}';
    return url;
  }

  static String _cleanText(String raw) {
    var text = raw.trim();
    text = text.replaceAllMapped(
      RegExp(r'<!\[CDATA\[(.*?)\]\]>', dotAll: true),
      (m) => m.group(1) ?? '',
    );
    text = text.replaceAll(RegExp(r'<[^>]+>'), ' ');
    text = _decodeEntities(text);
    return text.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static String _decodeEntities(String text) {
    var result = text
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&apos;', "'")
        .replaceAll('&#39;', "'")
        .replaceAll('&nbsp;', ' ');
    result = result.replaceAllMapped(
      RegExp(r'&#(\d+);'),
      (m) => String.fromCharCode(int.tryParse(m.group(1) ?? '') ?? 32),
    );
    result = result.replaceAllMapped(
      RegExp(r'&#x([0-9a-fA-F]+);'),
      (m) => String.fromCharCode(
        int.tryParse(m.group(1) ?? '', radix: 16) ?? 32,
      ),
    );
    return result;
  }

  static const Map<String, int> _arabicMonths = {
    'يناير': 1,
    'فبراير': 2,
    'مارس': 3,
    'أبريل': 4,
    'ابريل': 4,
    'مايو': 5,
    'يونيو': 6,
    'يوليو': 7,
    'أغسطس': 8,
    'اغسطس': 8,
    'سبتمبر': 9,
    'أكتوبر': 10,
    'اكتوبر': 10,
    'نوفمبر': 11,
    'ديسمبر': 12,
  };

  static const Map<String, int> _englishMonths = {
    'jan': 1,
    'feb': 2,
    'mar': 3,
    'apr': 4,
    'may': 5,
    'jun': 6,
    'jul': 7,
    'aug': 8,
    'sep': 9,
    'oct': 10,
    'nov': 11,
    'dec': 12,
  };

  /// Parses RFC-822, ISO-8601, and Arabic feed dates. Returns UTC.
  static DateTime? parseFeedDate(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return null;

    final iso = DateTime.tryParse(text);
    if (iso != null) return iso.toUtc();

    // Arabic: الأحد، 13 ديسمبر 2026 06:00 ص (Cairo time, UTC+2).
    final arabic = RegExp(
      r'(\d{1,2})\s+(\S+)\s+(\d{4})\s+(\d{1,2}):(\d{2})(?::(\d{2}))?\s*(ص|م)?',
    ).firstMatch(text);
    if (arabic != null && _arabicMonths.containsKey(arabic.group(2))) {
      var hour = int.parse(arabic.group(4)!);
      final marker = arabic.group(7);
      if (marker == 'م' && hour < 12) hour += 12;
      if (marker == 'ص' && hour == 12) hour = 0;
      return DateTime.utc(
        int.parse(arabic.group(3)!),
        _arabicMonths[arabic.group(2)]!,
        int.parse(arabic.group(1)!),
        hour,
        int.parse(arabic.group(5)!),
        int.tryParse(arabic.group(6) ?? '') ?? 0,
      ).subtract(const Duration(hours: 2));
    }

    // RFC-822: Sun, 13 Dec 2026 06:30:05 +0200 / GMT.
    final rfc = RegExp(
      r'(\d{1,2})\s+([A-Za-z]{3})[a-z]*\s+(\d{4})\s+'
      r'(\d{1,2}):(\d{2})(?::(\d{2}))?\s*([+-]\d{4}|GMT|UTC|UT|Z)?',
    ).firstMatch(text);
    if (rfc != null) {
      final month = _englishMonths[rfc.group(2)!.toLowerCase()];
      if (month == null) return null;
      var result = DateTime.utc(
        int.parse(rfc.group(3)!),
        month,
        int.parse(rfc.group(1)!),
        int.parse(rfc.group(4)!),
        int.parse(rfc.group(5)!),
        int.tryParse(rfc.group(6) ?? '') ?? 0,
      );
      final zone = rfc.group(7) ?? 'GMT';
      if (zone.startsWith('+') || zone.startsWith('-')) {
        final sign = zone.startsWith('-') ? -1 : 1;
        final offset = Duration(
          hours: int.parse(zone.substring(1, 3)),
          minutes: int.parse(zone.substring(3, 5)),
        );
        result = result.subtract(offset * sign);
      }
      return result;
    }
    return null;
  }
}

/// Fetches RSS feeds with Dio. Each feed fails independently: a dead
/// feed never blocks the others or the NewsAPI supplement.
class RssFeedClient {
  /// Disabled client for tests that inject a fake NewsAPI client:
  /// returns no RSS articles and never touches the network.
  RssFeedClient.disabled()
      : _dio = Dio(),
        _enabled = false;

  RssFeedClient({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 45),
                responseType: ResponseType.plain,
                headers: const {
                  'User-Agent': 'DlwaqtiNews/2.4 (RSS reader)',
                  'Accept':
                      'application/rss+xml, application/atom+xml, text/xml',
                },
              ),
            ),
        _enabled = true;

  final Dio _dio;
  final bool _enabled;

  Future<List<Article>> fetchFeed(RssFeedDefinition feed) async {
    if (!_enabled) return <Article>[];
    final response = await _dio.get<dynamic>(feed.url);
    final data = response.data;
    if (data is! String || data.isEmpty) return <Article>[];
    return RssParser.parse(
      data,
      sourceName: feed.sourceName,
      sourceId: feed.id,
    );
  }

  /// All feeds for a section merged; failures are skipped silently
  /// (the caller falls back to NewsAPI / cache and labels honestly).
  /// Each feed gets two retries with backoff: اليوم السابع can take ~30s cold, and a
  /// single timed-out sports fetch in 2.5.5 left the chip with only
  /// weeks-old NewsAPI items while health (already warm) passed.
  Future<List<Article>> fetchSection(List<RssFeedDefinition> feeds) async {
    final results = await Future.wait(
      feeds.map((feed) async {
        for (var attempt = 0; attempt < 3; attempt++) {
          var slowHost = false;
          try {
            final articles = await fetchFeed(feed);
            if (articles.isNotEmpty) return articles;
          } on DioException catch (error) {
            slowHost = error.type == DioExceptionType.connectionTimeout ||
                error.type == DioExceptionType.receiveTimeout ||
                error.type == DioExceptionType.sendTimeout;
          } catch (_) {
            // fall through to the next retry
          }
          // Back off only for a slow host; other failures retry at
          // once (also keeps widget tests free of pending timers).
          if (slowHost && attempt < 2) {
            await Future<void>.delayed(Duration(seconds: 2 + attempt * 3));
          }
        }
        return <Article>[];
      }),
    );
    return results.expand((list) => list).toList();
  }
}
