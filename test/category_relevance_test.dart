import 'package:breaking_news/shared/network/remote/news_queries.dart';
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

    test('all category is never filtered', () {
      expect(
        CategoryRelevance.isRelevant('all', 'أي عنوان', 'أي وصف'),
        isTrue,
      );
    });
  });
}
