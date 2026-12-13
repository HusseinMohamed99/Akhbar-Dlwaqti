import 'package:breaking_news/core/trust/source_trust.dart';
import 'package:breaking_news/shared/components/dlwaqti_icon.dart';
import 'package:breaking_news/shared/components/launcher.dart';
import 'package:breaking_news/shared/components/news_card.dart';
import 'package:breaking_news/shared/cubit/cubit.dart';
import 'package:breaking_news/shared/models/article.dart';
import 'package:breaking_news/shared/network/remote/rss_feeds.dart';
import 'package:breaking_news/shared/styles/dlwaqti_colors.dart';
import 'package:breaking_news/shared/styles/dlwaqti_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

AppBar _appBar(BuildContext context, String title) {
  final palette = DlwaqtiColors.of(context);
  return AppBar(
    backgroundColor: palette.background,
    foregroundColor: palette.ink,
    elevation: 0,
    title: Text(title, style: DlwaqtiTextStyles.cardTitle(color: palette.ink)),
  );
}

/// «اتأكد بنفسك»: paste a headline seen on social media; we search
/// our wired sources and answer honestly.
class VerifyClaimScreen extends StatefulWidget {
  const VerifyClaimScreen({super.key});

  @override
  State<VerifyClaimScreen> createState() => _VerifyClaimScreenState();
}

class _VerifyClaimScreenState extends State<VerifyClaimScreen> {
  final _controller = TextEditingController();
  bool _loading = false;
  List<Article>? _results;
  String _claim = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    final claim = _controller.text.trim();
    if (claim.isEmpty || _loading) return;
    setState(() {
      _loading = true;
      _claim = claim;
      _results = null;
    });
    final cubit = BlocProvider.of<NewsCubit>(context, listen: false);
    final results = await cubit.verifyClaim(claim);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _results = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);
    final results = _results;
    final distinctSources =
        results?.map((a) => a.source?.name).toSet().length ?? 0;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: _appBar(context, 'اتأكد بنفسك 🔎'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(
            'شفت خبر على السوشيال ميديا ومش متأكد؟ الصقه هنا وهنشوف '
            'مصادرنا الموثوقة نشرته ولا لا.',
            style: DlwaqtiTextStyles.label(color: palette.muted),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _controller,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'الصق العنوان أو الخبر هنا…',
              filled: true,
              fillColor: palette.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide(color: palette.border),
              ),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _loading ? null : _check,
            icon: _loading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.fact_check_rounded),
            label: Text(_loading ? 'بندور في المصادر…' : 'اتأكد دلوقتي'),
          ),
          if (results != null) ...[
            const SizedBox(height: 20),
            if (results.isEmpty)
              _VerdictCard(
                icon: Icons.help_outline_rounded,
                color: palette.amber,
                title: 'مش موجود في مصادرنا',
                body: 'دورنا على «$_claim» في المصادر اللي بنتابعها '
                    'وملقيناش أي مصدر موثوق ناشره. ده مش معناه إنه '
                    'غلط أكيد، بس معناه إنه لسه مش مؤكد من أي مصدر '
                    'رسمي — متشاركهوش على إنه حقيقة.',
              )
            else if (distinctSources >= 2)
              _VerdictCard(
                icon: Icons.verified_rounded,
                color: palette.primary,
                title: 'مؤكد من $distinctSources مصادر ✅',
                body: 'الخبر ده نشرته $distinctSources مصادر مختلفة '
                    'من اللي بنتابعهم. دي التغطيات بتاعتهم:',
              )
            else
              _VerdictCard(
                icon: Icons.hourglass_top_rounded,
                color: palette.amber,
                title: 'مصدر واحد بس — لسه مش مؤكد',
                body: 'لقينا الخبر عند مصدر واحد بس من مصادرنا. '
                    'استنى لما مصادر تانية تأكده قبل ما تعتمد عليه.',
              ),
            const SizedBox(height: 14),
            for (final article in results) ...[
              NewsCard(article: article, sectionLabel: 'اتأكد بنفسك'),
              const SizedBox(height: 12),
            ],
          ],
        ],
      ),
    );
  }
}

class _VerdictCard extends StatelessWidget {
  const _VerdictCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.45), width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon == Icons.verified_rounded)
            const DlwaqtiSeal(size: 40)
          else
            DlwaqtiIconBadge(
              icon: icon,
              size: 40,
              gradient: LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: [color, palette.amber],
                stops: const [0.25, 1.15],
              ),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: DlwaqtiTextStyles.cardTitle(color: palette.ink),
                ),
                const SizedBox(height: 6),
                Text(
                  body,
                  style: DlwaqtiTextStyles.label(color: palette.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// «مصادرنا»: who we read, tiers, how corroboration works, limits.
class OurSourcesScreen extends StatelessWidget {
  const OurSourcesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);
    return Scaffold(
      backgroundColor: palette.background,
      appBar: _appBar(context, 'مصادرنا 📰'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(
            'الأخبار بتيجي مباشرة من خلاصات رسمية للمصادر دي، '
            'بالإضافة لخدمة أخبار عالمية كمكمل:',
            style: DlwaqtiTextStyles.label(color: palette.muted),
          ),
          const SizedBox(height: 14),
          for (final feed in RssFeeds.all)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                feed.section == 'egypt'
                    ? Icons.flag_rounded
                    : Icons.public_rounded,
                color: palette.primary,
              ),
              title: Text(feed.sourceName),
              subtitle: Text(
                '${feed.section == 'egypt' ? 'مصر' : 'الوطن العربي'} • '
                '${SourceTrust.tierForName(feed.sourceName).label}',
              ),
            ),
          const SizedBox(height: 18),
          Text(
            'إزاي بنحسب التأكيد؟',
            style: DlwaqtiTextStyles.cardTitle(color: palette.ink),
          ),
          const SizedBox(height: 8),
          Text(
            '• «أكدته N مصادر»: نفس الخبر ظهر عند N مصادر مختلفة '
            'خلال ١٢ ساعة، فبنعرضهم كلهم وتقدر تقرأ كل نسخة.\n'
            '• «مصدر واحد — لسه مش مؤكد»: الخبر ظهر عند مصدر واحد '
            'بس لحد دلوقتي.\n'
            '• شريط «عاجل» ما بيظهرش غير للأخبار المؤكدة من '
            'مصدرين على الأقل أو من وكالة أنباء.\n'
            '• التأكيد بيتحسب على جهازك من العناوين المحمّلة، '
            'ومش ضمان مطلق إن الخبر صح — هو مؤشر قوة، والحكم '
            'الأخير ليك بعد ما تقرأ المصادر نفسها.',
            style: DlwaqtiTextStyles.label(color: palette.muted),
          ),
          const SizedBox(height: 18),
          Text(
            'الأسعار والطقس والمباريات',
            style: DlwaqtiTextStyles.cardTitle(color: palette.ink),
          ),
          const SizedBox(height: 8),
          Text(
            '• الطقس من Open-Meteo (بيانات CC BY 4.0).\n'
            '• الدولار والدهب من خدمة Naharda المجانية: سعر الدولار '
            'مرجعي، وسعر الدهب محسوب من السعر العالمي × سعر '
            'الصرف، فممكن يختلف عن سعر المحلات اللي بيضيف '
            'المصنعية.\n'
            '• المباريات من TheSportsDB (الخطة المجانية بتعرض '
            'المباراة الجاية وآخر نتيجة في الدوري المصري بس).\n'
            'كل رقم بيبان جنبه مصدره ووقت تحديثه.',
            style: DlwaqtiTextStyles.label(color: palette.muted),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () => launchURL(
              Uri.parse(
                'https://husseinmohamed99.github.io/Akhbar-Dlwaqti/privacy.html',
              ),
            ),
            icon: const Icon(Icons.privacy_tip_outlined),
            label: const Text('سياسة الخصوصية'),
          ),
        ],
      ),
    );
  }
}
