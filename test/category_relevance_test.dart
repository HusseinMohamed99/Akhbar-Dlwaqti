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

    test('fire investigation headlines excluded from health (2.5.3 leak)',
        () {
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

    test('all category is never filtered', () {
      expect(
        CategoryRelevance.isRelevant('all', 'أي عنوان', 'أي وصف'),
        isTrue,
      );
    });
  });
}
