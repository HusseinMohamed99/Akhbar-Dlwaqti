import 'package:breaking_news/shared/models/article.dart';
import 'package:breaking_news/shared/models/source_info.dart';

/// Home discovery sections for the Egyptian Arabic-first news experience.
enum NewsSection {
  egypt('مصر'),
  arabWorld('العالم العربي'),
  world('العالم');

  const NewsSection(this.label);

  final String label;
}

/// Verified Egypt category query backed by `v2/everything?language=ar`.
class EgyptCategoryFilter {
  const EgyptCategoryFilter({
    required this.key,
    required this.label,
    required this.query,
    required this.probedTotalResults,
  });

  final String key;
  final String label;
  final String query;
  final int probedTotalResults;
}

/// Live-probed queries and source allowlists for NewsAPI.org endpoints.
///
/// Only Egypt categories whose live probe count met the `>= 10` threshold
/// are exposed in [egyptCategories]. Dropped categories (`business`: 3,
/// `technology`: 1, `science`: 5, `entertainment`: 2) are preserved in
/// [probedEgyptCategories] for testability and auditability.
class NewsQueries {
  const NewsQueries._();

  static const int minCategoryProbeCount = 10;

  static const List<EgyptCategoryFilter> probedEgyptCategories = [
    EgyptCategoryFilter(
      key: 'all',
      label: 'الكل',
      query: 'مصر',
      probedTotalResults: 188,
    ),
    EgyptCategoryFilter(
      key: 'sports',
      label: 'رياضة',
      query: 'مصر AND (رياضة OR كرة القدم OR الأهلي OR الزمالك OR الدوري)',
      probedTotalResults: 19,
    ),
    EgyptCategoryFilter(
      key: 'business',
      label: 'اقتصاد',
      query: 'مصر AND (اقتصاد OR البورصة OR الجنيه OR استثمار OR أسعار)',
      probedTotalResults: 3,
    ),
    EgyptCategoryFilter(
      key: 'technology',
      label: 'تكنولوجيا',
      query: 'مصر AND (تكنولوجيا OR اتصالات OR إنترنت)',
      probedTotalResults: 1,
    ),
    EgyptCategoryFilter(
      key: 'health',
      label: 'صحة',
      query: 'مصر AND (وزارة الصحة OR هيئة الدواء OR التأمين الصحي '
          'OR لقاح OR أطباء OR مستشفيات OR صحة)',
      probedTotalResults: 25,
    ),
    EgyptCategoryFilter(
      key: 'science',
      label: 'علوم',
      query: 'مصر AND (علوم OR بحث علمي OR جامعة)',
      probedTotalResults: 5,
    ),
    EgyptCategoryFilter(
      key: 'entertainment',
      label: 'ترفيه',
      query: 'مصر AND (فن OR سينما OR مسلسل OR أغنية)',
      probedTotalResults: 2,
    ),
  ];

  /// Active Egypt category chips meeting the >= 10 probe threshold:
  /// All (`الكل`, 188), Sports (`رياضة`, 19), Health (`صحة`, 25).
  static final List<EgyptCategoryFilter> egyptCategories = probedEgyptCategories
      .where((c) => c.probedTotalResults >= minCategoryProbeCount)
      .toList(growable: false);

  /// Arab World `v2/everything` query (143 chars, under NewsAPI's 500-char cap).
  static const String arabWorldQuery =
      'السعودية OR الإمارات OR قطر OR الكويت OR الأردن OR المغرب OR العراق '
      'OR سوريا OR لبنان OR ليبيا OR السودان OR اليمن OR عمان OR البحرين '
      'OR فلسطين';

  /// Preferred World English outlets checked against `sources?language=en`.
  static const List<String> preferredWorldSourceIds = [
    'bbc-news',
    'associated-press',
    'al-jazeera-english',
    'cnn',
    'the-guardian',
    'sky-news',
  ];

  /// Filters live `sources?language=en` entries to the requested major outlets,
  /// preserving [preferredWorldSourceIds] order and ignoring absent outlets.
  static List<String> resolveWorldSourceIds(List<SourceInfo> enSources) {
    final available =
        enSources.map((s) => s.id).where((id) => id.isNotEmpty).toSet();
    return preferredWorldSourceIds
        .where(available.contains)
        .toList(growable: false);
  }
}

/// Client-side relevance guard for keyword category feeds.
///
/// NewsAPI `everything` matches the query anywhere in title/description/
/// content, so a police story mentioning «مستشفى» (a suspect taken to
/// hospital) leaked into the health feed. An article only stays in a
/// category when its title/description actually carries a category
/// keyword, and crime/police headlines are dropped unless a strong
/// category term is in the title itself.
class CategoryRelevance {
  const CategoryRelevance._();

  static const Map<String, List<String>> _include = {
    'health': [
      'صحة',
      'مستشفى',
      'مستشفيات',
      'طبي',
      'أطباء',
      'طبيب',
      'لقاح',
      'فيروس',
      'مرض',
      'أمراض',
      'علاج',
      'دواء',
      'أدوية',
      'جراحة',
      'عيادة',
      'تمريض',
      'إسعاف',
      'سرطان',
      'سكري',
      'وباء',
      'عدوى',
      'تطعيم',
      'صحي',
      'العناية المركزة',
      'غسيل الكلى',
      'طب',
      'مرضى',
      'هيئة الدواء',
      'التأمين الصحي',
      'الصحة العالمية',
      'منظمة الصحة',
      'تغذية',
      'إدمان',
      'نفسية',
      'القلب',
      'الكلى',
      'الكبد',
      'حمل',
      'ولادة',
      'أسنان',
      'بشرة',
      'شعر',
      'وزن',
      'سمنة',
      'ضغط',
      'كولسترول',
      'أنفلونزا',
      'إنفلونزا',
      'كورونا',
      'حساسية',
      'التهاب',
      'ألم',
      'صداع',
      'نوم',
    ],
    'sports': [
      'رياضة',
      'رياضي',
      'الأهلي',
      'الزمالك',
      'الدوري',
      'مباراة',
      'كرة القدم',
      'كرة',
      'منتخب',
      'لاعب',
      'مدرب',
      'بطولة',
      'كأس',
      'هدف',
      'أهداف',
      'ملعب',
      'اتحاد الكرة',
      'أولمبي',
    ],
  };

  /// Strong terms that keep an article even beside an exclusion term.
  /// «مستشفى»/«مصابين»/«ضحايا» are deliberately absent: police and
  /// disaster stories mention them often (2.5.3 fire-investigation leak).
  static const Map<String, List<String>> _strongTitle = {
    'health': [
      'وزارة الصحة',
      'لقاح',
      'فيروس',
      'وباء',
      'تطعيم',
      'حملة صحية',
      'علاج',
      'دواء',
      'عملية جراحية',
      'سرطان',
      'سكري',
      'ضغط الدم',
    ],
    'sports': ['الأهلي', 'الزمالك', 'مباراة', 'الدوري', 'منتخب'],
  };

  /// Crime/disaster/investigation title terms: excluded from category
  /// feeds unless a strong category term is in the title itself.
  static const List<String> _excludeTitle = [
    'شرطة',
    'مباحث',
    'القبض',
    'ضبط',
    'جريمة',
    'قتل',
    'سرقة',
    'مخدرات',
    'نيابة',
    'محكمة',
    'متهم',
    'حبس',
    'سجن',
    'بلاغ',
    'حريق',
    'كارثة',
    'تحقيق',
    'جثة',
    'جثث',
    'ضحايا',
    'حادث',
    'انفجار',
    'انهيار',
    'غرق',
    'مصرع',
    'قتلى',
    'مصابين',
    'إصابات',
    'تصادم',
    'انقلاب',
  ];

  /// Hard exclusions: dropped even beside a strong category term.
  /// The BBC gold-mining headline «…تنظيم التنقيب الأهلي عن الذهب؟»
  /// carries «الأهلي» (a sports strong term) with a mining meaning,
  /// so the strong-term override must not rescue it (2.5.5 leak).
  static const List<String> _hardExcludeTitle = [
    'تنقيب',
    'الدهابة',
    'مناجم',
  ];

  /// [sectionFeed] items come from a verified category section feed
  /// (e.g. اليوم السابع «صحة وطب»): they skip the keyword-include check
  /// — many genuine health headlines carry no keyword («تنميل اليدين…»)
  /// — but the disaster/crime exclusion still applies in full.
  static bool isRelevant(
    String categoryKey,
    String? title,
    String? description, {
    bool sectionFeed = false,
  }) {
    final include = _include[categoryKey];
    if (include == null) return true; // 'all' and unknown: no filtering.
    final t = title ?? '';
    if (_hardExcludeTitle.any(t.contains)) return false;
    // NewsAPI matches the query anywhere in title/description/content,
    // so a BBC gold-mining story whose body mentions football leaked
    // into رياضة (2.5.5). Non-section items must carry a category term
    // in the TITLE itself; description-only matches are dropped.
    if (!sectionFeed && !include.any(t.contains)) return false;
    if (_excludeTitle.any(t.contains)) {
      final strong = _strongTitle[categoryKey] ?? const <String>[];
      return strong.any(t.contains);
    }
    return true;
  }
}

/// Freshness policy for the صحة/رياضة category chips (2.5.6).
///
/// The merged pool (section RSS + NewsAPI supplement) is sorted newest
/// first. Whenever at least one item is within [maxAge], anything
/// older (or undated) is dropped, so weeks-old NewsAPI items — including
/// stale «مباشر» live blogs — never pad the feed while any fresh item
/// exists (2.5.6 kept them below 10 fresh and an 11-day-old headline
/// surfaced third). Only an all-stale pool is kept whole (sorted), so
/// the chip still shows something honest instead of going empty.
class CategoryFeedPolicy {
  const CategoryFeedPolicy._();

  static const Duration maxAge = Duration(days: 7);

  static List<Article> apply(List<Article> articles, {DateTime? now}) {
    final sorted = List<Article>.from(articles)
      ..sort((a, b) {
        final aDate = a.publishedAt;
        final bDate = b.publishedAt;
        if (aDate == null && bDate == null) return 0;
        if (aDate == null) return 1;
        if (bDate == null) return -1;
        return bDate.compareTo(aDate);
      });
    final cutoff = (now ?? DateTime.now()).subtract(maxAge);
    bool isFresh(Article a) =>
        a.publishedAt != null && !a.publishedAt!.isBefore(cutoff);
    final fresh = sorted.where(isFresh).toList();
    return fresh.isNotEmpty ? fresh : sorted;
  }
}
