/// Honest source tiers for the outlets this app actually wires.
///
/// A tier describes what kind of outlet published the story — it is
/// not a claim that the story is true. Corroboration (the same story
/// in several independent outlets) is computed separately.
enum SourceTier {
  /// Official agency / wire service.
  agency('وكالة أنباء'),

  /// Broadcast news channel / public broadcaster.
  broadcaster('قناة إخبارية'),

  /// Newspaper / news site with an editorial newsroom.
  newspaper('صحيفة'),

  /// Anything else (unknown or unclassified outlet).
  other('مصدر إخباري');

  const SourceTier(this.label);

  final String label;
}

class SourceTrust {
  const SourceTrust._();

  static const Map<String, SourceTier> _byName = {
    // Wired RSS sources (verified 2026-12-13).
    'المصري اليوم': SourceTier.newspaper,
    'اليوم السابع': SourceTier.newspaper,
    'سكاي نيوز عربية': SourceTier.broadcaster,
    'الجزيرة نت': SourceTier.broadcaster,
    'بي بي سي عربي': SourceTier.broadcaster,
    // NewsAPI outlets used by the app.
    'associated press': SourceTier.agency,
    'ap news': SourceTier.agency,
    'bbc news': SourceTier.broadcaster,
    'al jazeera english': SourceTier.broadcaster,
    'cnn': SourceTier.broadcaster,
    'sky news': SourceTier.broadcaster,
    'the guardian': SourceTier.newspaper,
    'argaam': SourceTier.newspaper,
    'أرقام': SourceTier.newspaper,
    'sabq': SourceTier.newspaper,
    'سبق': SourceTier.newspaper,
    'google news sa': SourceTier.other,
  };

  static SourceTier tierForName(String? sourceName) {
    final key = (sourceName ?? '').trim().toLowerCase();
    return _byName[key] ?? SourceTier.other;
  }

  /// Only an agency/wire story may be shown as breaking on its own;
  /// everything else needs corroboration from another outlet.
  static bool isOfficialTier(String? sourceName) =>
      tierForName(sourceName) == SourceTier.agency;
}
