import 'package:breaking_news/shared/models/article.dart';
import 'package:breaking_news/shared/network/remote/news_queries.dart';
import 'package:breaking_news/shared/network/remote/rss_feeds.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CategoryRelevance (2.5.2 health leakage fix)', () {
    test('police headline mentioning hospital is excluded from health', () {
      expect(
        CategoryRelevance.isRelevant(
          'health',
          'ضبط المتهم في واقعة الاعتداء ونقله إلى مستشفى تحت حراسة الشرطة',
          'ألقت مباحث القاهرة القبض على المتهم وتم نقله للمستشفى',
        ),
        isFalse,
      );
    });

    test('genuine health headline passes', () {
      expect(
        CategoryRelevance.isRelevant(
          'health',
          'وزارة الصحة تعلن بدء حملة تطعيم جديدة ضد فيروس الإنفلونزا',
          'تبدأ الحملة في جميع المستشفيات والعيادات الحكومية',
        ),
        isTrue,
      );
    });

    test('off-topic headline without health keyword is excluded', () {
      expect(
        CategoryRelevance.isRelevant(
          'health',
          'ارتفاع أسعار الذهب في الأسواق المصرية اليوم',
          'سجل عيار 21 مستوى جديدًا',
        ),
        isFalse,
      );
    });

    test('sports: match headline passes, police headline excluded', () {
      expect(
        CategoryRelevance.isRelevant(
          'sports',
          'الأهلي يفوز على الزمالك في مباراة الدوري',
          'سجل هدف الفوز في الدقيقة الأخيرة',
        ),
        isTrue,
      );
      expect(
        CategoryRelevance.isRelevant(
          'sports',
          'الشرطة تضبط تشكيلًا عصابيًا لسرقة السيارات',
          'تم القبض على المتهمين وإحالتهم للنيابة',
        ),
        isFalse,
      );
    });

    test('fire investigation headlines excluded from health (2.5.3 leak)', () {
      expect(
        CategoryRelevance.isRelevant(
          'health',
          'مصر.. آخر تطورات التحقيق بكارثة حريق دائري الوراق في الجيزة '
              'وعدد الجثث التي تم تحديد هويتها',
          'نقل المصابين إلى مستشفى قريب وسيارات إسعاف في موقع الحريق',
        ),
        isFalse,
      );
      expect(
        CategoryRelevance.isRelevant(
          'health',
          'مصر.. آخر تطورات حادث حريق دائري الوراق: تحديد هوية 27 جثة '
              'من الضحايا',
          'وصلت فرق الإسعاف ونقلت المصابين للمستشفيات',
        ),
        isFalse,
      );
    });

    test('disaster terms with strong health title still pass', () {
      expect(
        CategoryRelevance.isRelevant(
          'health',
          'وزارة الصحة: علاج مصابين حريق الوراق في مستشفيات الجيزة',
          'تتابع الوزارة حالة المصابين',
        ),
        isTrue,
      );
      expect(
        CategoryRelevance.isRelevant(
          'health',
          'لقاح جديد يقلل إصابات فيروس الإنفلونزا هذا الشتاء',
          'أعلنت وزارة الصحة توفره في العيادات',
        ),
        isTrue,
      );
    });

    test('sports unchanged: disaster headline excluded, match passes', () {
      expect(
        CategoryRelevance.isRelevant(
          'sports',
          'حريق يلتهم مخزنًا قرب ملعب كرة القدم والتحقيق جارٍ',
          'كرة القدم تتوقف مؤقتًا',
        ),
        isFalse,
      );
      expect(
        CategoryRelevance.isRelevant(
          'sports',
          'منتخب مصر يفوز في مباراة ودية',
          'هدف وحيد حسم اللقاء',
        ),
        isTrue,
      );
    });

    test('2.5.5: broadened health include terms pass', () {
      for (final title in [
        'هيئة الدواء تعلن توافر أدوية جديدة بالصيدليات',
        'التأمين الصحي يفتح باب التسجيل للمواطنين',
        'خبراء تغذية يحذرون من الإفراط في السكر',
        'الصحة العالمية تحذر من موجة إنفلونزا جديدة',
        'دراسة: قلة النوم ترفع خطر أمراض القلب',
      ]) {
        expect(
          CategoryRelevance.isRelevant('health', title, ''),
          isTrue,
          reason: title,
        );
      }
    });

    test('2.5.5: section feed bypasses include, never exclusion', () {
      // Genuine section headline with no include keyword passes only
      // as a section-feed item.
      expect(
        CategoryRelevance.isRelevant(
          'health',
          'تنميل اليدين مش مجرد وضعية نوم خاطئة.. 7 أسباب تستدعى الانتباه؟',
          '',
          sectionFeed: true,
        ),
        isTrue,
      );
      // The الوراق fire headlines stay excluded even from a section feed.
      for (final title in [
        'مصر.. آخر تطورات التحقيق بكارثة حريق دائري الوراق في الجيزة '
            'وعدد الجثث التي تم تحديد هويتها',
        'مصر.. آخر تطورات حادث حريق دائري الوراق: تحديد هوية 27 جثة '
            'من الضحايا',
      ]) {
        expect(
          CategoryRelevance.isRelevant('health', title, 'مصابين بالمستشفى',
              sectionFeed: true),
          isFalse,
          reason: title,
        );
      }
    });

    test('2.5.6: gold-mining headline excluded from sports', () {
      expect(
        CategoryRelevance.isRelevant(
          'sports',
          'الذهب و"الدهابة" والعرجاني: كيف تسعى مصر لتنظيم التنقيب '
              'الأهلي عن الذهب؟',
          'تنظيم التنقيب الأهلي عن الذهب في مصر',
        ),
        isFalse,
      );
    });

    test('2.5.6: category term must be in title, not only description', () {
      expect(
        CategoryRelevance.isRelevant(
          'sports',
          'قرارات جديدة بشأن تنظيم الأسواق المصرية',
          'تحدث التقرير عن كرة القدم والدوري المصري',
        ),
        isFalse,
      );
      expect(
        CategoryRelevance.isRelevant(
          'health',
          'قرارات جديدة بشأن تنظيم الأسواق المصرية',
          'تحدث التقرير عن وزارة الصحة والمستشفيات',
        ),
        isFalse,
      );
    });

    test('all category is never filtered', () {
      expect(
        CategoryRelevance.isRelevant('all', 'أي عنوان', 'أي وصف'),
        isTrue,
      );
    });
  });

  group('CategoryFeedPolicy (2.5.6 sports freshness)', () {
    final now = DateTime.utc(2026, 12, 13, 20);

    Article item(String title, Duration age) => Article(
          title: title,
          publishedAt: now.subtract(age),
        );

    test('fresh section items top the feed, newest first', () {
      final pool = [
        item('مباشر.. مباراة مصر ضد اليونان', const Duration(days: 24)),
        item('الأهلي يكشف موقفه من ضم إبراهيم عادل', const Duration(hours: 1)),
        item('لجنة الحكام تغلق ملف الاستعانة بعمر أرتان فى الدوري',
            const Duration(minutes: 30)),
        for (var i = 0; i < 10; i++)
          item('خبر رياضي حديث $i', Duration(hours: 2 + i)),
      ];
      final result = CategoryFeedPolicy.apply(pool, now: now);
      expect(result.first.title, contains('لجنة الحكام'));
      expect(result[1].title, contains('الأهلي يكشف'));
      // >=10 fresh items exist, so the 24-day-old «مباشر» is dropped.
      expect(result.any((a) => a.title!.contains('مباشر')), isFalse);
      expect(result.length, 12);
    });

    test('stale items dropped whenever any fresh item exists (2.5.7)', () {
      // Mac 2.5.6: only 2 fresh NewsAPI items, so the old policy kept
      // an 11-day-old headline third. Any fresh item now drops stale.
      final pool = [
        item('مباشر حفل جوائز الاتحاد الأفريقي', const Duration(days: 11)),
        item('خبر حديث', const Duration(days: 2)),
        item('خبر أقدم', const Duration(days: 18)),
      ];
      final result = CategoryFeedPolicy.apply(pool, now: now);
      expect(result.map((a) => a.title), ['خبر حديث']);
    });

    test('all-stale pool kept whole, sorted newest first', () {
      final pool = [
        item('خبر قديم', const Duration(days: 27)),
        item('خبر أقدم', const Duration(days: 18)),
      ];
      final result = CategoryFeedPolicy.apply(pool, now: now);
      expect(result.map((a) => a.title), ['خبر أقدم', 'خبر قديم']);
    });

    test('captured youm7 sports payload surfaces fresh, newest first', () {
      // Real SectionID=298 items captured 2026-12-13 (Arabic dates).
      const xml = '<rss><channel>'
          '<item><title><![CDATA[الأهلي في ديسمبر.. كيف يوازن قمصان بين '
          'الدوري والكونفدرالية؟]]></title>'
          '<pubDate>الأحد، 13 ديسمبر 2026 09:00 م</pubDate></item>'
          '<item><title><![CDATA[لجنة الحكام تغلق ملف الاستعانة بـ عمر '
          'أرتان فى الدوري المصري]]></title>'
          '<pubDate>الأحد، 13 ديسمبر 2026 08:30 م</pubDate></item>'
          '<item><title><![CDATA[الزمالك يفوز على سيتى كلوب ويصعد لدور '
          'الـ16 بكأس مصر لكرة اليد]]></title>'
          '<pubDate>الأحد، 13 ديسمبر 2026 06:58 م</pubDate></item>'
          '</channel></rss>';
      final parsed = RssParser.parse(xml,
          sourceName: 'اليوم السابع', sourceId: 'youm7-sports');
      expect(parsed.length, 3);
      final kept = parsed
          .where((a) => CategoryRelevance.isRelevant(
              'sports', a.title, a.description,
              sectionFeed: true))
          .toList();
      expect(kept.length, 3);
      final pool = [
        ...kept,
        item('مباشر حفل جوائز الاتحاد الأفريقي', const Duration(days: 11)),
      ];
      final result = CategoryFeedPolicy.apply(pool, now: now);
      expect(result.length, 3);
      expect(result.first.title, contains('الأهلي في ديسمبر'));
      expect(
          result.every((a) =>
              a.publishedAt != null &&
              now.difference(a.publishedAt!) <= const Duration(days: 7)),
          isTrue);
    });

    test('undated items sort last and drop when 10+ fresh exist', () {
      final pool = [
        const Article(title: 'من غير تاريخ'),
        for (var i = 0; i < 10; i++) item('حديث $i', Duration(hours: i + 1)),
      ];
      final result = CategoryFeedPolicy.apply(pool, now: now);
      expect(result.length, 10);
      expect(result.any((a) => a.title == 'من غير تاريخ'), isFalse);
    });
  });
}
