import 'dart:convert';

import 'package:breaking_news/core/preferences/source_preferences.dart';
import 'package:breaking_news/core/services/notifications/notification_models.dart';
import 'package:breaking_news/shared/models/article.dart';

/// Real-file backup of everything the user keeps on this device:
/// saved articles, followed topics, custom topics, muted
/// sources/keywords, section order, notification preferences,
/// theme, article font size and recent searches.
///
/// The file is plain JSON the user owns — shared/saved anywhere
/// (Drive, Files, chat) and imported back by pasting its contents.
/// No account, no server: the backup never leaves the user's hands.
class DlwaqtiBackup {
  const DlwaqtiBackup({
    required this.savedArticles,
    required this.followedTopicKeys,
    required this.customTopics,
    required this.sourcePreferences,
    required this.notificationPreferences,
    required this.themePreferenceName,
    required this.articleFontScale,
    required this.recentSearches,
  });

  static const String appMarker = 'akhbar-dlwaqti';
  static const int formatVersion = 1;
  static const String fileName = 'dlwaqti-backup.json';

  final List<Article> savedArticles;
  final List<String> followedTopicKeys;
  final List<String> customTopics;
  final SourcePreferences sourcePreferences;
  final NotificationPreferences notificationPreferences;
  final String themePreferenceName;
  final double articleFontScale;
  final List<String> recentSearches;

  String encode() => const JsonEncoder.withIndent('  ').convert(
        <String, dynamic>{
          'app': appMarker,
          'backupVersion': formatVersion,
          'exportedAt': DateTime.now().toUtc().toIso8601String(),
          'savedArticles': savedArticles.map((a) => a.toJson()).toList(),
          'followedTopicKeys': followedTopicKeys,
          'customTopics': customTopics,
          'sourcePreferences': jsonDecode(sourcePreferences.encode()),
          'notificationPreferences': notificationPreferences.toJson(),
          'themePreference': themePreferenceName,
          'articleFontScale': articleFontScale,
          'recentSearches': recentSearches,
        },
      );

  /// Parses a backup file's contents. Returns null for anything that
  /// is not a Dlwaqti backup (wrong app marker, broken JSON, …) so a
  /// bad paste can never wipe the user's data.
  static DlwaqtiBackup? decode(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw.trim());
      if (decoded is! Map) return null;
      final map = Map<String, dynamic>.from(decoded);
      if (map['app'] != appMarker) return null;
      List<String> strings(String key) =>
          (map[key] as List?)?.whereType<String>().toList() ?? <String>[];
      final saved = (map['savedArticles'] as List?)
              ?.whereType<Map>()
              .map((item) => Article.fromJson(Map<String, dynamic>.from(item)))
              .toList() ??
          <Article>[];
      final sourceRaw = map['sourcePreferences'];
      final notifRaw = map['notificationPreferences'];
      return DlwaqtiBackup(
        savedArticles: saved,
        followedTopicKeys: strings('followedTopicKeys'),
        customTopics: strings('customTopics'),
        sourcePreferences: SourcePreferences.decode(
          sourceRaw == null ? null : jsonEncode(sourceRaw),
        ),
        notificationPreferences: notifRaw is Map
            ? NotificationPreferences.fromJson(
                Map<String, dynamic>.from(notifRaw),
              )
            : const NotificationPreferences(),
        themePreferenceName: map['themePreference'] as String? ?? 'system',
        articleFontScale: (map['articleFontScale'] as num?)?.toDouble() ?? 1.0,
        recentSearches: strings('recentSearches'),
      );
    } catch (_) {
      return null;
    }
  }
}
