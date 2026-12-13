import 'package:breaking_news/core/utils/article_feed_quality.dart';
import 'package:breaking_news/shared/models/article.dart';
import 'package:breaking_news/shared/network/remote/rss_feeds.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RssParser real feed shapes (probed 2026-12-13)', () {
    test('المصري اليوم shape: link/title/description/pubDate +0200', () {
      const xml = '''
<rss version="2.0"><channel><title>المصري اليوم | أخبار</title>
<item>
<link>https://www.almasryalyoum.com/news/details/4436580</link>
<title>اليوم.. نظر دعوى سحب ترخيص مدرسة</title>
<description>تنظر محكمة القضاء الإداري بمجلس الدولة، اليوم الأحد...</description>
<pubDate>Sun, 13 Dec 2026 06:00:03 +0200</pubDate>
</item></channel></rss>''';
      final articles = RssParser.parse(
        xml,
        sourceName: 'المصري اليوم',
        sourceId: 'almasryalyoum',
      );
      expect(articles, hasLength(1));
      expect(articles.single.source?.name, 'المصري اليوم');
      expect(articles.single.url, contains('4436580'));
      expect(articles.single.publishedAt, DateTime.utc(2026, 12, 13, 4, 0, 3));
      expect(articles.single.hasImage, isFalse);
    });

    test('اليوم السابع shape: CDATA title + Arabic pubDate', () {
      const xml = '''
<rss><channel><item>
<title><![CDATA[قانون البناء يحدد ضوابط صيانة العقارات]]></title>
<description><![CDATA[قانون البناء يحدد ضوابط صيانة العقارات]]> المصدر:اليوم السابع</description>
<link>https://www.youm7.com/story/2026/12/13/x/1</link>
<pubDate>الأحد، 13 ديسمبر 2026 06:00 ص</pubDate>
</item>
<item>
<title><![CDATA[خبر مسائي]]></title>
<link>https://www.youm7.com/story/2026/12/12/y/2</link>
<pubDate>السبت، 12 ديسمبر 2026 11:00 م</pubDate>
</item></channel></rss>''';
      final articles = RssParser.parse(
        xml,
        sourceName: 'اليوم السابع',
        sourceId: 'youm7-politics',
      );
      expect(articles, hasLength(2));
      expect(articles.first.title, contains('قانون البناء'));
      // 06:00 Cairo (UTC+2) = 04:00 UTC.
      expect(articles.first.publishedAt, DateTime.utc(2026, 12, 13, 4));
      // 11:00 PM Cairo = 21:00 UTC.
      expect(articles.last.publishedAt, DateTime.utc(2026, 12, 12, 21));
    });

    test('سكاي نيوز shape: GMT date + author', () {
      const xml = '''
<rss><channel><item>
<title>ترامب: لا نفكر في عمل عسكري ضد كوبا</title>
<link>https://www.skynewsarabia.com/world/1910863</link>
<pubDate>Sun, 13 Dec 2026 03:17:31 GMT</pubDate>
<author>سكاي نيوز عربية - أبوظبي</author>
</item></channel></rss>''';
      final articles = RssParser.parse(
        xml,
        sourceName: 'سكاي نيوز عربية',
        sourceId: 'skynewsarabia',
      );
      expect(
          articles.single.publishedAt, DateTime.utc(2026, 12, 13, 3, 17, 31));
      expect(articles.single.author, contains('سكاي نيوز'));
    });

    test('الجزيرة shape: +0300 date, category ignored, entities decoded', () {
      const xml = '''
<rss><channel><item>
<title>فانس: عصر العولمة انتهى &amp; يحذر</title>
<link>https://www.aljazeera.net/news/2026/12/13/x?traffic_source=rss</link>
<pubDate>Sun, 13 Dec 2026 02:35:13 +0300</pubDate>
<category>أخبار</category>
<description>وصف الخبر</description>
</item></channel></rss>''';
      final articles = RssParser.parse(
        xml,
        sourceName: 'الجزيرة نت',
        sourceId: 'aljazeera-net',
      );
      expect(articles.single.title, contains('&'));
      expect(
          articles.single.publishedAt, DateTime.utc(2026, 12, 12, 23, 35, 13));
    });

    test('media thumbnail / enclosure / img images are picked up', () {
      const xml = '''
<rss xmlns:media="http://search.yahoo.com/mrss/"><channel>
<item><title>أ</title><link>https://x/1</link>
<media:thumbnail url="https://img.example/a.jpg"/></item>
<item><title>ب</title><link>https://x/2</link>
<enclosure url="https://img.example/b.jpg" type="image/jpeg"/></item>
<item><title>ج</title><link>https://x/3</link>
<description>&lt;img src="https://img.example/c.jpg"/&gt; نص</description></item>
</channel></rss>''';
      final articles = RssParser.parse(xml, sourceName: 'مصدر', sourceId: 'x');
      expect(articles.map((a) => a.urlToImage), [
        'https://img.example/a.jpg',
        'https://img.example/b.jpg',
        'https://img.example/c.jpg',
      ]);
    });

    test('content:encoded kept as full body; malformed items skipped', () {
      const xml = '''
<rss xmlns:content="http://purl.org/rss/1.0/modules/content/"><channel>
<item><title></title><link>https://x/0</link></item>
<item><title>خبر كامل</title><link>https://x/1</link>
<description>ملخص</description>
<content:encoded><![CDATA[<p>النص الكامل للخبر هنا.</p>]]></content:encoded>
</item></channel></rss>''';
      final articles = RssParser.parse(xml, sourceName: 'مصدر', sourceId: 'x');
      expect(articles, hasLength(1));
      expect(articles.single.content, contains('النص الكامل'));
      expect(articles.single.description, 'ملخص');
    });

    test('garbage input returns empty, never throws', () {
      expect(
          RssParser.parse('not xml', sourceName: 'x', sourceId: 'x'), isEmpty);
      expect(RssParser.parse('', sourceName: 'x', sourceId: 'x'), isEmpty);
    });
  });

  group('mergeAndSortArticles', () {
    Article make(String title, String url, DateTime? at) => Article(
          title: title,
          url: url,
          publishedAt: at,
          source: const Source(name: 'مصدر'),
        );

    test('merges sources, dedupes by url/title, sorts newest first', () {
      final merged = mergeAndSortArticles([
        [
          make('خبر قديم', 'https://a/1', DateTime.utc(2026, 12, 13, 1)),
          make('خبر جديد', 'https://a/2', DateTime.utc(2026, 12, 13, 5)),
        ],
        [
          make('خبر جديد', 'https://b/2', DateTime.utc(2026, 12, 13, 5)),
          make('خبر بلا تاريخ', 'https://b/3', null),
        ],
      ]);
      expect(merged.map((a) => a.title), [
        'خبر جديد',
        'خبر قديم',
        'خبر بلا تاريخ',
      ]);
    });
  });

  group('feed registry', () {
    test('egypt and arab feeds are the verified official ones', () {
      expect(RssFeeds.egypt.map((f) => f.sourceName),
          containsAll(['المصري اليوم', 'اليوم السابع']));
      expect(
        RssFeeds.arabWorld.map((f) => f.sourceName),
        containsAll(['سكاي نيوز عربية', 'الجزيرة نت', 'بي بي سي عربي']),
      );
      expect(RssFeeds.bySourceInfoId('rss:skynewsarabia')?.sourceName,
          'سكاي نيوز عربية');
      expect(RssFeeds.bySourceInfoId('unknown'), isNull);
      // 2.5.5: verified اليوم السابع section feeds for صحة/رياضة chips.
      expect(RssFeeds.health.single.url, contains('SectionID=245'));
      expect(RssFeeds.sports.first.url, contains('SectionID=298'));
      // 2.5.7: second independent sports source so one slow/blocked
      // host cannot starve the رياضة chip again.
      expect(RssFeeds.sports.length, 2);
      expect(RssFeeds.sports.last.url,
          'https://www.skynewsarabia.com/rss/sport.xml');
      expect(RssFeeds.bySourceInfoId('rss:youm7-health')?.sourceName,
          'اليوم السابع');
    });
  });
}
