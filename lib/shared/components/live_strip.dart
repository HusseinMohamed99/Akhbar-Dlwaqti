import 'package:breaking_news/core/services/live_data.dart';
import 'package:breaking_news/shared/components/article_date.dart';
import 'package:breaking_news/shared/components/dlwaqti_icon.dart';
import 'package:breaking_news/shared/styles/dlwaqti_colors.dart';
import 'package:breaking_news/shared/styles/dlwaqti_text_styles.dart';
import 'package:flutter/material.dart';

/// One elegant horizontally scrollable row: Cairo weather, USD/EGP,
/// gold 21k, next/last Egyptian league match. Every number carries
/// its source; stale cache is labeled honestly.
class LiveStrip extends StatelessWidget {
  const LiveStrip({super.key, required this.snapshot});

  final LiveSnapshot? snapshot;

  @override
  Widget build(BuildContext context) {
    final data = snapshot;
    if (data == null || data.isEmpty) return const SizedBox.shrink();
    final updated = formatArabicTimeAgo(data.fetchedAt);
    // Fresh and cached values both carry their update time; cached data
    // is labeled «آخر تحديث», fresh data shows when it was fetched
    // («الآن» right after loading).
    final staleLabel = updated.isEmpty
        ? ''
        : data.fromCache
            ? ' • آخر تحديث $updated'
            : updated == 'الآن'
                ? ' • اتحدث الآن'
                : ' • اتحدث $updated';

    final chips = <Widget>[];
    if (data.temperatureC != null) {
      chips.add(_chip(
        context,
        icon: Icons.wb_sunny_rounded,
        title:
            'القاهرة ${data.temperatureC!.round()}° ${weatherCodeLabel(data.weatherCode)}',
        subtitle: 'Open-Meteo$staleLabel',
      ));
    }
    if (data.usdEgp != null) {
      chips.add(_chip(
        context,
        icon: Icons.attach_money_rounded,
        title: 'الدولار ${data.usdEgp!.toStringAsFixed(2)} جنيه',
        subtitle: 'سعر مرجعي • Naharda$staleLabel',
      ));
    }
    if (data.gold21EgpPerGram != null) {
      chips.add(_chip(
        context,
        icon: Icons.circle_rounded,
        title: 'دهب عيار ٢١: ${data.gold21EgpPerGram!.round()} جنيه/جرام',
        subtitle: 'محسوب عالميًا، من غير مصنعية • Naharda$staleLabel',
      ));
    }
    final next = data.nextMatch;
    if (next != null) {
      chips.add(_chip(
        context,
        icon: Icons.sports_soccer_rounded,
        title: '${next.homeTeam} × ${next.awayTeam}',
        subtitle: 'المباراة الجاية في الدوري • TheSportsDB$staleLabel',
      ));
    }
    final last = data.lastMatch;
    if (last != null && last.homeScore != null) {
      chips.add(_chip(
        context,
        icon: Icons.emoji_events_rounded,
        title:
            '${last.homeTeam} ${last.homeScore} - ${last.awayScore} ${last.awayTeam}',
        subtitle: 'آخر نتيجة في الدوري • TheSportsDB$staleLabel',
      ));
    }
    if (chips.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 62,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: chips.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, index) => chips[index],
      ),
    );
  }

  Widget _chip(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final palette = DlwaqtiColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DlwaqtiIconBadge(icon: icon, size: 34),
          const SizedBox(width: 8),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: DlwaqtiTextStyles.boldLabel(color: palette.ink)
                    .copyWith(fontSize: 13),
              ),
              Text(
                subtitle,
                style: DlwaqtiTextStyles.meta(color: palette.muted)
                    .copyWith(fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
