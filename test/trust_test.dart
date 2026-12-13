import 'package:breaking_news/core/trust/corroboration.dart';
import 'package:breaking_news/core/trust/source_trust.dart';
import 'package:breaking_news/shared/models/article.dart';
import 'package:flutter_test/flutter_test.dart';

Article make(String title, String source, {DateTime? at, String? url}) {
  return Article(
    title: title,
    source: Source(name: source),
    publishedAt: at ?? DateTime.utc(2026, 12, 13, 6),
    url: url ?? 'https://example.com/${title.hashCode}',
  );
}

void main() {
  group('Arabic normalization', () {
    test('folds diacritics, ة/ه, ي/ى, hamza variants, punctuation', () {
      expect(
        Corroboration.normalizeTitle('الحُكومةُ تُعلنُ زيادةَ الأسعار!'),
        Corroboration.normalizeTitle('الحكومه تعلن زياده الاسعار'),
      );
      expect(
        Corroboration.normalizeTitle('على مصر'),
        Corroboration.normalizeTitle('علي مصر'),
      );
    });

    test('same story with different wording matches', () {
      final a =
          make('الحكومة تعلن زيادة أسعار الوقود بداية من الغد', 'المصري اليوم');
      final b = make('زيادة أسعار الوقود في مصر بداية من الغد', 'اليوم السابع');
      expect(Corroboration.isSameStory(a, b), isTrue);
    });

    test('different stories do not match', () {
      final a = make('الأهلي يفوز على الزمالك في مباراة القمة', 'المصري اليوم');
      final b = make('طقس حار غدا على القاهرة والمحافظات', 'اليوم السابع');
      expect(Corroboration.isSameStory(a, b), isFalse);
    });

    test('same headline outside 12h window does not match', () {
      final a = make('الحكومة تعلن زيادة أسعار الوقود', 'المصري اليوم',
          at: DateTime.utc(2026, 12, 13, 6));
      final b = make('الحكومة تعلن زيادة أسعار الوقود', 'اليوم السابع',
          at: DateTime.utc(2026, 12, 14, 6));
      expect(Corroboration.isSameStory(a, b), isFalse);
    });
  });

  group('annotate', () {
    test('counts distinct outlets only, never same-source duplicates', () {
      final pool = [
        make('الحكومة تعلن زيادة أسعار الوقود بداية من الغد', 'المصري اليوم'),
        make('الحكومة تعلن زيادة أسعار الوقود بداية من الغد', 'المصري اليوم',
            url: 'https://example.com/dup'),
        make('زيادة أسعار الوقود في مصر بداية من الغد', 'اليوم السابع'),
        make('الأهلي يستعد لمباراة القمة أمام الزمالك', 'المصري اليوم'),
      ];
      final result = Corroboration.annotate(pool);
      expect(result, hasLength(2));
      final fuel = result.firstWhere((a) => a.title!.contains('الوقود'));
      expect(fuel.corroborationCount, 2);
      expect(fuel.isCorroborated, isTrue);
      expect(fuel.corroboratingSources.single.name, isNot(fuel.source?.name));
      final ahly = result.firstWhere((a) => a.title!.contains('الأهلي'));
      expect(ahly.corroborationCount, 1);
      expect(ahly.isCorroborated, isFalse);
    });

    test('muted sources are excluded and never count', () {
      final pool = [
        make('الحكومة تعلن زيادة أسعار الوقود بداية من الغد', 'المصري اليوم'),
        make('زيادة أسعار الوقود في مصر بداية من الغد', 'اليوم السابع'),
      ];
      final result = Corroboration.annotate(
        pool,
        mutedSources: {'اليوم السابع'},
      );
      expect(result, hasLength(1));
      expect(result.single.corroborationCount, 1);
    });
  });

  group('breaking eligibility', () {
    test('single-source newspaper story is not breaking', () {
      final a = make('خبر من مصدر واحد', 'المصري اليوم');
      expect(Corroboration.isBreakingEligible(a), isFalse);
      expect(Corroboration.pickBreaking([a]), isNull);
    });

    test('corroborated story is breaking', () {
      final a =
          make('خبر مؤكد', 'المصري اليوم').copyWith(corroborationCount: 3);
      expect(Corroboration.isBreakingEligible(a), isTrue);
    });

    test('single agency wire story is breaking', () {
      final a = make('Wire story', 'Associated Press');
      expect(Corroboration.isBreakingEligible(a), isTrue);
      expect(SourceTrust.tierForName('Associated Press'), SourceTier.agency);
      expect(SourceTrust.tierForName('المصري اليوم'), SourceTier.newspaper);
      expect(
          SourceTrust.tierForName('سكاي نيوز عربية'), SourceTier.broadcaster);
      expect(SourceTrust.tierForName('unknown outlet'), SourceTier.other);
    });
  });

  group('matchClaim (اتأكد بنفسك)', () {
    final pool = [
      make('الحكومة تعلن زيادة أسعار الوقود بداية من الغد', 'المصري اليوم'),
      make('زيادة أسعار الوقود في مصر بداية من الغد', 'اليوم السابع'),
      make('الأهلي يفوز على الزمالك في القمة', 'المصري اليوم'),
    ];

    test('finds corroborated coverage across outlets', () {
      final matches =
          Corroboration.matchClaim('زيادة أسعار الوقود من الغد', pool);
      expect(matches.map((a) => a.source?.name),
          containsAll(['المصري اليوم', 'اليوم السابع']));
    });

    test('not found returns empty (never claims false)', () {
      expect(
        Corroboration.matchClaim('إلغاء امتحانات الثانوية العامة نهائيا', pool),
        isEmpty,
      );
    });
  });

  test('article corroboration survives json round-trip', () {
    final a = make('خبر', 'المصري اليوم').copyWith(
      corroborationCount: 2,
      corroboratingSources: const [
        CorroboratingSource(
          name: 'اليوم السابع',
          title: 'خبر',
          url: 'https://example.com/1',
        ),
      ],
    );
    final restored = Article.fromJson(a.toJson());
    expect(restored.corroborationCount, 2);
    expect(restored.corroboratingSources.single.name, 'اليوم السابع');
  });
}
