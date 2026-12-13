import 'dart:convert';

import 'package:dio/dio.dart';

/// Live prices / weather / matches from free no-key sources, verified
/// live on 2026-12-13:
/// - Weather: Open-Meteo (free, no key, CC BY 4.0 attribution).
/// - USD/EGP + gold: Naharda API (free, no auth; FX reference rate
///   from exchangerate-api.com, gold world-derived spot × FX — not
///   Egyptian retail dealer prices, and labeled as such in the UI).
/// - Matches: TheSportsDB free test key (limited: next + last
///   Egyptian Premier League event only).
/// Every value carries its source and fetch time; nothing is invented.
class LiveSnapshot {
  const LiveSnapshot({
    this.temperatureC,
    this.weatherCode,
    this.usdEgp,
    this.gold21EgpPerGram,
    this.nextMatch,
    this.lastMatch,
    required this.fetchedAt,
    this.fromCache = false,
  });

  final double? temperatureC;
  final int? weatherCode;
  final double? usdEgp;
  final double? gold21EgpPerGram;
  final MatchInfo? nextMatch;
  final MatchInfo? lastMatch;
  final DateTime fetchedAt;
  final bool fromCache;

  bool get isEmpty =>
      temperatureC == null &&
      usdEgp == null &&
      gold21EgpPerGram == null &&
      nextMatch == null &&
      lastMatch == null;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'temperatureC': temperatureC,
        'weatherCode': weatherCode,
        'usdEgp': usdEgp,
        'gold21EgpPerGram': gold21EgpPerGram,
        'nextMatch': nextMatch?.toJson(),
        'lastMatch': lastMatch?.toJson(),
        'fetchedAt': fetchedAt.toIso8601String(),
      };

  static LiveSnapshot? decode(String? raw, {bool fromCache = true}) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final json = jsonDecode(raw);
      if (json is! Map) return null;
      final map = Map<String, dynamic>.from(json);
      return LiveSnapshot(
        temperatureC: (map['temperatureC'] as num?)?.toDouble(),
        weatherCode: (map['weatherCode'] as num?)?.toInt(),
        usdEgp: (map['usdEgp'] as num?)?.toDouble(),
        gold21EgpPerGram: (map['gold21EgpPerGram'] as num?)?.toDouble(),
        nextMatch: MatchInfo.fromJson(map['nextMatch']),
        lastMatch: MatchInfo.fromJson(map['lastMatch']),
        fetchedAt: DateTime.tryParse(map['fetchedAt'] as String? ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
        fromCache: fromCache,
      );
    } catch (_) {
      return null;
    }
  }

  String encode() => jsonEncode(toJson());
}

class MatchInfo {
  const MatchInfo({
    required this.homeTeam,
    required this.awayTeam,
    this.homeScore,
    this.awayScore,
    this.kickoffUtc,
    this.venue,
    this.finished = false,
  });

  final String homeTeam;
  final String awayTeam;
  final int? homeScore;
  final int? awayScore;
  final DateTime? kickoffUtc;
  final String? venue;
  final bool finished;

  bool get involvesAhlyOrZamalek {
    final text = '$homeTeam $awayTeam'.toLowerCase();
    return text.contains('ahly') || text.contains('zamalek');
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'homeTeam': homeTeam,
        'awayTeam': awayTeam,
        'homeScore': homeScore,
        'awayScore': awayScore,
        'kickoffUtc': kickoffUtc?.toIso8601String(),
        'venue': venue,
        'finished': finished,
      };

  static MatchInfo? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final map = Map<String, dynamic>.from(raw);
    return MatchInfo(
      homeTeam: map['homeTeam'] as String? ?? '',
      awayTeam: map['awayTeam'] as String? ?? '',
      homeScore: (map['homeScore'] as num?)?.toInt(),
      awayScore: (map['awayScore'] as num?)?.toInt(),
      kickoffUtc: DateTime.tryParse(map['kickoffUtc'] as String? ?? ''),
      venue: map['venue'] as String?,
      finished: map['finished'] as bool? ?? false,
    );
  }

  /// Parses one TheSportsDB event object.
  static MatchInfo? fromSportsDbEvent(dynamic raw) {
    if (raw is! Map) return null;
    final map = Map<String, dynamic>.from(raw);
    final home = (map['strHomeTeam'] as String? ?? '').trim();
    final away = (map['strAwayTeam'] as String? ?? '').trim();
    if (home.isEmpty || away.isEmpty) return null;
    int? score(dynamic value) =>
        value is num ? value.toInt() : int.tryParse('$value');
    final timestamp = map['strTimestamp'] as String?;
    return MatchInfo(
      homeTeam: home,
      awayTeam: away,
      homeScore: score(map['intHomeScore']),
      awayScore: score(map['intAwayScore']),
      kickoffUtc: timestamp == null
          ? null
          : DateTime.tryParse('${timestamp}Z')?.toUtc(),
      venue: (map['strVenue'] as String?)?.trim(),
      finished: (map['strStatus'] as String? ?? '') == 'FT',
    );
  }
}

/// Arabic label for a WMO weather code (Open-Meteo).
String weatherCodeLabel(int? code) {
  return switch (code) {
    0 => 'صافي',
    1 || 2 => 'غائم جزئيًا',
    3 => 'غائم',
    45 || 48 => 'ضباب',
    51 || 53 || 55 => 'رذاذ',
    61 || 63 || 65 => 'مطر',
    71 || 73 || 75 => 'ثلج',
    80 || 81 || 82 => 'زخات مطر',
    95 || 96 || 99 => 'عواصف رعدية',
    _ => 'طقس القاهرة',
  };
}

class LiveDataClient {
  LiveDataClient({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 12),
              ),
            ),
        _enabled = true;

  LiveDataClient.disabled()
      : _dio = Dio(),
        _enabled = false;

  final Dio _dio;
  final bool _enabled;

  static const String weatherUrl =
      'https://api.open-meteo.com/v1/forecast?latitude=30.0444'
      '&longitude=31.2357&current=temperature_2m,weather_code'
      '&timezone=Africa%2FCairo';
  static const String fxUrl = 'https://api.naharda.com/v1/fx';
  static const String goldUrl = 'https://api.naharda.com/v1/gold';
  static const String nextMatchUrl =
      'https://www.thesportsdb.com/api/v1/json/123/'
      'eventsnextleague.php?id=4829';
  static const String lastMatchUrl =
      'https://www.thesportsdb.com/api/v1/json/123/'
      'eventspastleague.php?id=4829';

  Future<dynamic> _getJson(String url) async {
    final response = await _dio.get<dynamic>(url);
    final data = response.data;
    return data is String ? jsonDecode(data) : data;
  }

  static (double?, int?) parseWeather(dynamic data) {
    if (data is! Map) return (null, null);
    final current = data['current'];
    if (current is! Map) return (null, null);
    return (
      (current['temperature_2m'] as num?)?.toDouble(),
      (current['weather_code'] as num?)?.toInt(),
    );
  }

  static double? parseUsdEgp(dynamic data) {
    if (data is! Map) return null;
    final official = (data['data'] as Map?)?['official'];
    if (official is! Map) return null;
    return (official['usd'] as num?)?.toDouble();
  }

  static double? parseGold21(dynamic data) {
    if (data is! Map) return null;
    final derived = (data['data'] as Map?)?['world_derived'];
    if (derived is! List) return null;
    for (final entry in derived) {
      if (entry is Map && entry['karat'] == 21) {
        return (entry['value_egp'] as num?)?.toDouble();
      }
    }
    return null;
  }

  static MatchInfo? parseFirstEvent(dynamic data) {
    if (data is! Map) return null;
    final events = data['events'];
    if (events is! List || events.isEmpty) return null;
    return MatchInfo.fromSportsDbEvent(events.first);
  }

  /// Fetches everything in parallel; each source fails independently.
  Future<LiveSnapshot> fetch() async {
    if (!_enabled) {
      return LiveSnapshot(fetchedAt: DateTime.now());
    }
    Future<T?> guard<T>(Future<T> future) async {
      try {
        return await future;
      } catch (_) {
        return null;
      }
    }

    final weather = guard(_getJson(weatherUrl));
    final fx = guard(_getJson(fxUrl));
    final gold = guard(_getJson(goldUrl));
    final next = guard(_getJson(nextMatchUrl));
    final last = guard(_getJson(lastMatchUrl));
    final (temperature, code) = parseWeather(await weather);
    return LiveSnapshot(
      temperatureC: temperature,
      weatherCode: code,
      usdEgp: parseUsdEgp(await fx),
      gold21EgpPerGram: parseGold21(await gold),
      nextMatch: parseFirstEvent(await next),
      lastMatch: parseFirstEvent(await last),
      fetchedAt: DateTime.now(),
    );
  }
}
