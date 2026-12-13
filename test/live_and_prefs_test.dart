import 'package:breaking_news/core/digest/morning_digest.dart';
import 'package:breaking_news/core/preferences/source_preferences.dart';
import 'package:breaking_news/core/services/live_data.dart';
import 'package:breaking_news/shared/models/article.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('live data parsers (real shapes probed 2026-12-13)', () {
    test('open-meteo weather', () {
      final (temp, code) = LiveDataClient.parseWeather({
        'current': {'temperature_2m': 8.3, 'weather_code': 0},
      });
      expect(temp, 8.3);
      expect(code, 0);
      expect(weatherCodeLabel(0), 'صافي');
      expect(weatherCodeLabel(61), 'مطر');
    });

    test('naharda fx + gold', () {
      expect(
        LiveDataClient.parseUsdEgp({
          'data': {
            'official': {'usd': 54.24},
          },
        }),
        54.24,
      );
      expect(
        LiveDataClient.parseGold21({
          'data': {
            'world_derived': [
              {'karat': 18, 'value_egp': 4880.49},
              {'karat': 21, 'value_egp': 5693.91},
              {'karat': 24, 'value_egp': 6507.32},
            ],
          },
        }),
        5693.91,
      );
    });

    test('thesportsdb next/last league event', () {
      final next = LiveDataClient.parseFirstEvent({
        'events': [
          {
            'strHomeTeam': 'Smouha',
            'strAwayTeam': 'Zamalek',
            'strTimestamp': '2026-12-14T15:00:00',
            'strStatus': 'NS',
            'strVenue': 'Alexandria Stadium',
          },
        ],
      });
      expect(next?.involvesAhlyOrZamalek, isTrue);
      expect(next?.kickoffUtc, DateTime.utc(2026, 12, 14, 15));
      final last = LiveDataClient.parseFirstEvent({
        'events': [
          {
            'strHomeTeam': 'Abou Qir Fertilizers',
            'strAwayTeam': 'Smouha',
            'intHomeScore': '1',
            'intAwayScore': '0',
            'strStatus': 'FT',
          },
        ],
      });
      expect(last?.finished, isTrue);
      expect(last?.homeScore, 1);
    });

    test('snapshot cache round-trip keeps stale label data', () {
      final snapshot = LiveSnapshot(
        temperatureC: 8.3,
        usdEgp: 54.24,
        fetchedAt: DateTime.utc(2026, 12, 13, 6),
      );
      final restored = LiveSnapshot.decode(snapshot.encode());
      expect(restored?.usdEgp, 54.24);
      expect(restored?.fromCache, isTrue);
      expect(LiveSnapshot.decode('garbage'), isNull);
    });
  });

  group('source preferences', () {
    test('mute source/keyword + section order persist', () {
      const prefs = SourcePreferences(
        mutedSources: {'اليوم السابع'},
        mutedKeywords: ['فضيحة'],
        sectionOrder: ['world', 'egypt', 'arabWorld'],
      );
      final restored = SourcePreferences.decode(prefs.encode());
      expect(restored.isSourceMuted('اليوم السابع'), isTrue);
      expect(restored.isSourceMuted('المصري اليوم'), isFalse);
      expect(restored.isTitleMuted('فضيحة جديدة في النادي'), isTrue);
      expect(restored.sectionOrder, ['world', 'egypt', 'arabWorld']);
    });

    test('decode repairs missing sections', () {
      final restored = SourcePreferences.decode('{"sectionOrder":["world"]}');
      expect(restored.sectionOrder, ['world', 'egypt', 'arabWorld']);
      expect(SourcePreferences.decode(null).sectionOrder,
          ['egypt', 'arabWorld', 'world']);
    });
  });

  group('morning digest', () {
    Article make(String title, int count, DateTime at) => Article(
          title: title,
          url: 'https://example.com/$title',
          publishedAt: at,
          corroborationCount: count,
          source: const Source(name: 'المصري اليوم'),
        );

    test('picks corroborated since yesterday evening, max 5', () {
      final now = DateTime(2026, 12, 13, 8);
      final pool = [
        make('قديم', 3, DateTime(2026, 12, 12, 10)),
        make('مؤكد أ', 3, DateTime(2026, 12, 12, 20)),
        make('مؤكد ب', 2, DateTime(2026, 12, 13, 6)),
        make('واحد', 1, DateTime(2026, 12, 13, 7)),
      ];
      final digest = MorningDigest.pick(pool, now: now);
      expect(digest.map((a) => a.title), ['مؤكد أ', 'مؤكد ب', 'واحد']);
    });

    test('notify once in the morning, quiet hours respected', () {
      expect(
        MorningDigest.shouldNotify(
          now: DateTime(2026, 12, 13, 8),
          lastDigestDate: null,
          enabled: true,
          isQuiet: false,
        ),
        isTrue,
      );
      expect(
        MorningDigest.shouldNotify(
          now: DateTime(2026, 12, 13, 8),
          lastDigestDate: '2026-12-13',
          enabled: true,
          isQuiet: false,
        ),
        isFalse,
      );
      expect(
        MorningDigest.shouldNotify(
          now: DateTime(2026, 12, 13, 5),
          lastDigestDate: null,
          enabled: true,
          isQuiet: true,
        ),
        isFalse,
      );
    });
  });
}
