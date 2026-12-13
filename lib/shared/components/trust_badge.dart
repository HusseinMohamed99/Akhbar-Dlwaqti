import 'package:breaking_news/core/trust/source_trust.dart';
import 'package:breaking_news/shared/components/dlwaqti_icon.dart';
import 'package:breaking_news/shared/components/launcher.dart';
import 'package:breaking_news/shared/models/article.dart';
import 'package:breaking_news/shared/styles/dlwaqti_colors.dart';
import 'package:breaking_news/shared/styles/dlwaqti_text_styles.dart';
import 'package:flutter/material.dart';

/// Trust row for an article: source tier + corroboration state.
/// Tapping a corroborated badge lists the other outlets with links.
class TrustBadge extends StatelessWidget {
  const TrustBadge({super.key, required this.article, this.compact = false});

  final Article article;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);
    final tier = SourceTrust.tierForName(article.source?.name);
    final corroborated = article.isCorroborated;
    final color = corroborated ? palette.primary : palette.amber;
    final label = corroborated
        ? 'أكدته ${article.corroborationCount} مصادر'
        : 'مصدر واحد — لسه مش مؤكد';

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        _chip(
          context,
          icon: corroborated
              ? Icons.verified_rounded
              : Icons.hourglass_top_rounded,
          seal: corroborated,
          text: label,
          color: color,
          onTap: corroborated && article.corroboratingSources.isNotEmpty
              ? () => _showSources(context)
              : null,
        ),
        if (!compact)
          _chip(
            context,
            icon: Icons.newspaper_rounded,
            text: tier.label,
            color: palette.muted,
          ),
      ],
    );
  }

  Widget _chip(
    BuildContext context, {
    required IconData icon,
    required String text,
    required Color color,
    VoidCallback? onTap,
    bool seal = false,
  }) {
    final palette = DlwaqtiColors.of(context);
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (seal)
            const DlwaqtiSeal(size: 16)
          else
            Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: DlwaqtiTextStyles.meta(color: palette.ink)
                .copyWith(fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
    if (onTap == null) return chip;
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: chip,
    );
  }

  void _open(String? url) {
    final uri = Uri.tryParse(url?.trim() ?? '');
    if (uri != null && uri.hasScheme) launchURL(uri);
  }

  void _showSources(BuildContext context) {
    final palette = DlwaqtiColors.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: palette.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'الخبر ده نشرته ${article.corroborationCount} مصادر',
                style: DlwaqtiTextStyles.cardTitle(color: palette.ink),
              ),
              const SizedBox(height: 4),
              Text(
                'كل مصدر منهم نشر الخبر بصياغته. دوس على أي مصدر عشان '
                'تقرأ الخبر من عنده.',
                style: DlwaqtiTextStyles.meta(color: palette.muted),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const DlwaqtiSeal(size: 26),
                title: Text(article.source?.name ?? ''),
                subtitle: Text(
                  article.title ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                onTap: () => _open(article.url),
              ),
              for (final other in article.corroboratingSources)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const DlwaqtiSeal(size: 26),
                  title: Text(other.name),
                  subtitle: Text(
                    other.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                  onTap: () => _open(other.url),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
