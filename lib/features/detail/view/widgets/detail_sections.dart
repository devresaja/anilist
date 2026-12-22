import 'package:anilist/core/router/app_router.dart';
import 'package:anilist/core/theme/app_theme.dart';
import 'package:anilist/data/models/anime_content.dart';
import 'package:anilist/shared/widgets/app_chip.dart';
import 'package:anilist/shared/widgets/net_image.dart';
import 'package:anilist/shared/widgets/section_header.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

/// Two-column grid of small labelled facts (studio, source, rating, …).
class FactsGrid extends StatelessWidget {
  const FactsGrid({super.key, required this.facts});

  final List<({String label, String value})> facts;

  @override
  Widget build(BuildContext context) {
    if (facts.isEmpty) return const SizedBox.shrink();
    const gap = 9.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - gap) / 2;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final fact in facts)
              SizedBox(
                width: width,
                child: Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fact.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        fact.value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Opening and ending themes. The API strings already carry "1: title by
/// artist (eps …)"; the leading number becomes the small badge instead.
class ThemesSection extends StatelessWidget {
  const ThemesSection({super.key, required this.themes});

  final AnimeThemes? themes;

  static String _clean(String raw) =>
      raw.replaceFirst(RegExp(r'^\d+:\s*'), '').trim();

  @override
  Widget build(BuildContext context) {
    final value = themes;
    if (value == null || value.isEmpty) return const SizedBox.shrink();

    final rows = <Widget>[
      for (var i = 0; i < value.openings.take(2).length; i++)
        _ThemeRow(
          badge: 'OP${i + 1}',
          text: _clean(value.openings[i]),
          tone: AppColors.primary,
        ),
      for (var i = 0; i < value.endings.take(2).length; i++)
        _ThemeRow(
          badge: 'ED${i + 1}',
          text: _clean(value.endings[i]),
          tone: AppColors.gold,
        ),
    ];

    final total = value.openings.length + value.endings.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          context.tr('detail_themes'),
          action: total > 4 ? context.tr('action_see_all') : null,
          onAction: total > 4 ? () => _showThemesSheet(context, value) : null,
        ),
        const SizedBox(height: 10),
        for (final (index, row) in rows.indexed)
          Padding(
            padding: EdgeInsets.only(bottom: index == rows.length - 1 ? 0 : 8),
            child: row,
          ),
      ],
    );
  }

  Future<void> _showThemesSheet(BuildContext context, AnimeThemes themes) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: (_) => _ThemesSheet(themes: themes),
    );
  }
}

class _ThemeRow extends StatelessWidget {
  const _ThemeRow({
    required this.badge,
    required this.text,
    required this.tone,
  });

  final String badge;
  final String text;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 30,
          padding: const EdgeInsets.symmetric(vertical: 3),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: tone.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            badge,
            style: TextStyle(
              fontSize: 8,
              height: 1.1,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.3,
              color: tone,
            ),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              height: 1.45,
              fontWeight: FontWeight.w600,
              color: AppColors.muted,
            ),
          ),
        ),
      ],
    );
  }
}

class _ThemesSheet extends StatefulWidget {
  const _ThemesSheet({required this.themes});

  final AnimeThemes themes;

  @override
  State<_ThemesSheet> createState() => _ThemesSheetState();
}

class _ThemesSheetState extends State<_ThemesSheet> {
  bool _showOpenings = true;

  @override
  Widget build(BuildContext context) {
    final items = _showOpenings
        ? widget.themes.openings
        : widget.themes.endings;

    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.all(12),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.sheet),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.surfaceHigh,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      context.tr('detail_themes'),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              child: Row(
                children: [
                  AppChip(
                    context.tr('theme_opening'),
                    active: _showOpenings,
                    onTap: () => setState(() => _showOpenings = true),
                  ),
                  const SizedBox(width: 8),
                  AppChip(
                    context.tr('theme_ending'),
                    active: !_showOpenings,
                    onTap: () => setState(() => _showOpenings = false),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) => _ThemeRow(
                  badge: '${_showOpenings ? 'OP' : 'ED'}${index + 1}',
                  text: ThemesSection._clean(items[index]),
                  tone: _showOpenings ? AppColors.primary : AppColors.gold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Related anime/manga grouped by relation type.
class RelationsSection extends StatelessWidget {
  const RelationsSection({super.key, required this.relations});

  final List<AnimeRelationGroup> relations;

  @override
  Widget build(BuildContext context) {
    if (relations.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(context.tr('detail_relations')),
        const SizedBox(height: 10),
        for (final (index, group) in relations.indexed) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              group.relation.toUpperCase(),
              style: const TextStyle(
                fontSize: 8.5,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.8,
                color: AppColors.dim,
              ),
            ),
          ),
          SizedBox(
            height: 138,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(right: 8),
              itemCount: group.entries.length,
              separatorBuilder: (_, _) => const SizedBox(width: 9),
              itemBuilder: (context, index) =>
                  _RelatedCard(entry: group.entries[index]),
            ),
          ),
          if (index != relations.length - 1) const SizedBox(height: 16),
        ],
      ],
    );
  }
}

class _RelatedCard extends StatelessWidget {
  const _RelatedCard({required this.entry});

  final RelatedEntry entry;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (entry.isAnime) {
          context.push(AppRoutes.anime(entry.id));
        } else {
          // Manga stays in the app now: detail lives in a real screen instead
          // of being thrown out to myanimelist.net.
          context.push(AppRoutes.manga(entry.id));
        }
      },
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 78,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 110,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  NetImage(entry.imageUrl ?? '', radius: AppRadius.card),
                  if (!entry.isAnime)
                    Positioned(
                      right: 5,
                      top: 5,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xD90B0C0D),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          (entry.mediaType ?? entry.type).toUpperCase(),
                          style: const TextStyle(
                            fontSize: 6.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.3,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 5),
            Text(
              entry.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 9,
                height: 1.25,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Community statistics: status counts and the 1–10 score distribution.
