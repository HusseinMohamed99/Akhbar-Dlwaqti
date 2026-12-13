import 'package:breaking_news/core/utils/article_feed_quality.dart';
import 'package:breaking_news/shared/models/article.dart';
import 'package:breaking_news/shared/network/remote/rss_feeds.dart';
import 'package:flutter_test/flutter_test.dart';

/// Payload shapes captured from the live feeds on 2026-12-13.
/// Coverage then: اليوم السابع 20/20 enclosure, Sky 63/63 + 100/100
/// enclosure (95x53), BBC Arabic 24/24 media:thumbnail (240px),
/// المصري اليوم 0 (no image in feed), الجزيرة نت 0/25 (no image).
void main() {
  Article parseOne(String item, {String source = 'مصدر'}) {
    final xml = '<rss><channel><item>$item</item></channel></rss>';
    final articles = RssParser.parse(xml, sourceName: source, sourceId: 'test');
    expect(articles, hasLength(1));
    return articles.single;
  }

  group('per-feed image shapes', () {
    test('اليوم السابع enclosure (image/jpge typo type)', () {
      final article = parseOne(
        '<title><![CDATA[خبر]]></title>'
        '<link><![CDATA[https://www.youm7.com/story/2026/12/13/x/1]]>'
        '</link>'
        '<enclosure url="https://img.youm7.com/large/20261213_1.jpg" '
        'length="5000" type="image/jpge"/>',
        source: 'اليوم السابع',
      );
      expect(
        article.urlToImage,
        'https://img.youm7.com/large/20261213_1.jpg',
      );
    });

    test('Sky enclosure 95x53 is upscaled to 800x450', () {
      final article = parseOne(
        '<title>خبر</title>'
        '<link>https://www.skynewsarabia.com/sport/1910998-x</link>'
        '<enclosure url="https://images.skynewsarabia.com/images/v1/'
        '2026/12/13/1910997/95/53/1-1910997.jpg" length="1000" '
        'type="image/jpeg" />',
        source: 'سكاي نيوز عربية',
      );
      expect(
        article.urlToImage,
        'https://images.skynewsarabia.com/images/v1/2026/12/13/'
        '1910997/800/450/1-1910997.jpg',
      );
    });

    test('BBC media:thumbnail 240 is upscaled to 976', () {
      final article = parseOne(
        '<title><![CDATA[خبر]]></title>'
        '<link>https://www.bbc.com/arabic/articles/c1</link>'
        '<media:thumbnail width="240" height="135" '
        'url="https://ichef.bbci.co.uk/ace/ws/240/cpsprodpb/b7aa/live/'
        'abc.png"/>',
        source: 'بي بي سي عربي',
      );
      expect(
        article.urlToImage,
        'https://ichef.bbci.co.uk/ace/ws/976/cpsprodpb/b7aa/live/abc.png',
      );
    });

    test('الجزيرة نت / المصري اليوم: no image in feed stays null', () {
      final article = parseOne(
        '<link>https://www.aljazeera.net/news/2026/12/13/x</link>'
        '<title>خبر بلا صورة</title>'
        '<description><![CDATA[وصف فقط]]></description>',
        source: 'الجزيرة نت',
      );
      expect(article.urlToImage, isNull);
      expect(article.hasImage, isFalse);
    });
  });

  group('other image locations', () {
    test('media:content picks the largest width, skips video', () {
      final article = parseOne(
        '<title>خبر</title><link>https://example.com/a</link>'
        '<media:content url="https://cdn.example.com/small.jpg" '
        'width="320" medium="image"/>'
        '<media:content url="https://cdn.example.com/clip.mp4" '
        'width="1920" medium="video"/>'
        '<media:content url="https://cdn.example.com/big.jpg" '
        'width="1280" medium="image"/>',
      );
      expect(article.urlToImage, 'https://cdn.example.com/big.jpg');
    });

    test('itunes:image href', () {
      final article = parseOne(
        '<title>خبر</title><link>https://example.com/a</link>'
        '<itunes:image href="https://cdn.example.com/cover.jpg"/>',
      );
      expect(article.urlToImage, 'https://cdn.example.com/cover.jpg');
    });

    test('escaped img inside content:encoded', () {
      final article = parseOne(
        '<title>خبر</title><link>https://example.com/a</link>'
        '<content:encoded><![CDATA[<p>نص</p>'
        '<img src="https://cdn.example.com/inline.jpg">]]></content:encoded>',
      );
      expect(article.urlToImage, 'https://cdn.example.com/inline.jpg');
    });

    test('entity-escaped img in description', () {
      final article = parseOne(
        '<title>خبر</title><link>https://example.com/a</link>'
        '<description>&lt;img src="https://cdn.example.com/e.jpg"&gt;'
        ' وصف</description>',
      );
      expect(article.urlToImage, 'https://cdn.example.com/e.jpg');
    });

    test('srcset picks largest width descriptor', () {
      final article = parseOne(
        '<title>خبر</title><link>https://example.com/a</link>'
        '<description><![CDATA[<img src="https://cdn.example.com/s.jpg" '
        'srcset="https://cdn.example.com/s.jpg 320w, '
        'https://cdn.example.com/l.jpg 1024w">]]></description>',
      );
      expect(article.urlToImage, 'https://cdn.example.com/l.jpg');
    });

    test('protocol-relative and http URLs become https', () {
      final proto = parseOne(
        '<title>خبر</title><link>https://example.com/a</link>'
        '<enclosure url="//cdn.example.com/p.jpg" type="image/jpeg"/>',
      );
      expect(proto.urlToImage, 'https://cdn.example.com/p.jpg');

      final http = parseOne(
        '<title>خبر</title><link>https://example.com/a</link>'
        '<enclosure url="http://cdn.example.com/h.jpg" type="image/jpeg"/>',
      );
      expect(http.urlToImage, 'https://cdn.example.com/h.jpg');
    });

    test('site-relative URL resolves against the article link', () {
      final article = parseOne(
        '<title>خبر</title>'
        '<link>https://www.example.com/news/story-1</link>'
        '<description><![CDATA[<img src="/images/hero.jpg">]]>'
        '</description>',
      );
      expect(article.urlToImage, 'https://www.example.com/images/hero.jpg');
    });

    test('audio enclosure and svg and tracking pixel are skipped', () {
      final article = parseOne(
        '<title>خبر</title><link>https://example.com/a</link>'
        '<enclosure url="https://cdn.example.com/ep.mp3" '
        'type="audio/mpeg"/>'
        '<media:thumbnail url="https://cdn.example.com/logo.svg" '
        'width="600"/>'
        '<media:thumbnail url="https://cdn.example.com/pixel.gif" '
        'width="1"/>',
      );
      expect(article.urlToImage, isNull);
    });

    test('entities in image URL are decoded', () {
      final article = parseOne(
        '<title>خبر</title><link>https://example.com/a</link>'
        '<enclosure url="https://cdn.example.com/i.jpg?w=800&amp;h=450" '
        'type="image/jpeg"/>',
      );
      expect(article.urlToImage, 'https://cdn.example.com/i.jpg?w=800&h=450');
    });
  });

  group('dedupe keeps the copy with an image', () {
    test('imageless first copy does not hide a duplicate photo', () {
      final noImage = const Article(
        source: Source(id: 'rss:almasryalyoum', name: 'المصري اليوم'),
        title: 'نفس الخبر',
        url: 'https://www.almasryalyoum.com/news/details/1',
      );
      final withImage = const Article(
        source: Source(id: 'rss:youm7-politics', name: 'اليوم السابع'),
        title: 'نفس الخبر',
        url: 'https://www.youm7.com/story/2026/12/13/x/1',
        urlToImage: 'https://img.youm7.com/large/1.jpg',
      );
      final result = dedupeArticles([noImage, withImage]);
      expect(result, hasLength(1));
      expect(result.single.urlToImage, 'https://img.youm7.com/large/1.jpg');
    });
  });
}
