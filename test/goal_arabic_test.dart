import 'package:breaking_news/core/backup/dlwaqti_backup.dart';
import 'package:breaking_news/core/preferences/source_preferences.dart';
import 'package:breaking_news/core/services/notifications/notification_models.dart';
import 'package:breaking_news/shared/components/share_card.dart';
import 'package:breaking_news/shared/models/article.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('هدف المستخدم: بياناتي ترجع زي ما هي', () {
    test('النسخة الاحتياطية بتحفظ المحفوظات والاهتمامات والإعدادات', () {
      const backup = DlwaqtiBackup(
        savedArticles: [],
        followedTopicKeys: ['sports'],
        customTopics: ['الأهلي'],
        sourcePreferences: SourcePreferences(
          mutedSources: {'example'},
          mutedKeywords: ['إعلان'],
        ),
        notificationPreferences: NotificationPreferences(sports: true),
        themePreferenceName: 'dark',
        articleFontScale: 1.2,
        recentSearches: ['الدهب'],
      );
      final restored = DlwaqtiBackup.decode(backup.encode());
      expect(restored, isNotNull);
      expect(restored!.followedTopicKeys, ['sports']);
      expect(restored.customTopics, ['الأهلي']);
      expect(restored.sourcePreferences.mutedKeywords, ['إعلان']);
      expect(restored.notificationPreferences.sports, isTrue);
      expect(restored.themePreferenceName, 'dark');
      expect(restored.recentSearches, ['الدهب']);
    });

    test('ملف غلط ما يمسحش بياناتي', () {
      expect(DlwaqtiBackup.decode('مش ملف نسخة احتياطية'), isNull);
      expect(DlwaqtiBackup.decode('{"app":"تطبيق تاني"}'), isNull);
      expect(DlwaqtiBackup.decode(''), isNull);
    });
  });

  group('هدف المستخدم: المشاركة بصورة بهوية التطبيق', () {
    testWidgets('بطاقة المشاركة فيها اسم التطبيق والعنوان والمصدر',
        (tester) async {
      final article = Article.fromJson(const {
        'title': 'عنوان خبر مهم',
        'url': 'https://example.com/news',
        'source': {'name': 'مصدر الخبر'},
      });
      await tester.pumpWidget(
        MaterialApp(home: DlwaqtiShareCard(article: article)),
      );
      expect(find.text('أخبار دلوقتي'), findsOneWidget);
      expect(find.text('عنوان خبر مهم'), findsOneWidget);
      expect(find.text('المصدر: مصدر الخبر'), findsOneWidget);
    });
  });
}
