import 'dart:convert';

/// User source/topic personalization, persisted locally only.
/// Muted sources never appear in feeds and never count toward
/// corroboration. Muted keywords hide matching headlines.
class SourcePreferences {
  const SourcePreferences({
    this.mutedSources = const {},
    this.mutedKeywords = const [],
    this.sectionOrder = const ['egypt', 'arabWorld', 'world'],
  });

  /// Lowercase source names.
  final Set<String> mutedSources;
  final List<String> mutedKeywords;

  /// NewsSection keys in the user's preferred ring order.
  final List<String> sectionOrder;

  SourcePreferences copyWith({
    Set<String>? mutedSources,
    List<String>? mutedKeywords,
    List<String>? sectionOrder,
  }) {
    return SourcePreferences(
      mutedSources: mutedSources ?? this.mutedSources,
      mutedKeywords: mutedKeywords ?? this.mutedKeywords,
      sectionOrder: sectionOrder ?? this.sectionOrder,
    );
  }

  bool isSourceMuted(String? sourceName) =>
      mutedSources.contains((sourceName ?? '').trim().toLowerCase());

  bool isTitleMuted(String? title) {
    final text = (title ?? '').trim();
    if (text.isEmpty) return false;
    return mutedKeywords.any(
      (keyword) => keyword.trim().isNotEmpty && text.contains(keyword.trim()),
    );
  }

  String encode() => jsonEncode(<String, dynamic>{
        'mutedSources': mutedSources.toList(),
        'mutedKeywords': mutedKeywords,
        'sectionOrder': sectionOrder,
      });

  static SourcePreferences decode(String? raw) {
    if (raw == null || raw.isEmpty) return const SourcePreferences();
    try {
      final json = jsonDecode(raw);
      if (json is! Map) return const SourcePreferences();
      final map = Map<String, dynamic>.from(json);
      List<String> strings(String key) =>
          (map[key] as List?)?.whereType<String>().toList() ?? const [];
      final order = strings('sectionOrder')
          .where((key) => const ['egypt', 'arabWorld', 'world'].contains(key))
          .toList();
      for (final key in const ['egypt', 'arabWorld', 'world']) {
        if (!order.contains(key)) order.add(key);
      }
      return SourcePreferences(
        mutedSources:
            strings('mutedSources').map((s) => s.toLowerCase()).toSet(),
        mutedKeywords: strings('mutedKeywords'),
        sectionOrder: order,
      );
    } catch (_) {
      return const SourcePreferences();
    }
  }
}
