import 'package:anilist/data/models/anime.dart';
import 'package:anilist/shared/widgets/poster_card.dart';
import 'package:anilist/shared/widgets/section_header.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

/// Horizontal poster rail with a deliberate right-edge peek.
class AnimeRail extends StatelessWidget {
  const AnimeRail({
    super.key,
    required this.title,
    required this.items,
    this.cardWidth = 112,
    this.showRank = false,
    this.showMeta = true,
    this.actionLabel,
    this.onAction,
    this.onTapItem,
    this.padding = const EdgeInsets.only(left: 20, right: 8),
  });

  final String title;
  final List<Anime> items;
  final double cardWidth;
  final bool showRank;
  final bool showMeta;
  final String? actionLabel;
  final VoidCallback? onAction;
  final void Function(Anime anime)? onTapItem;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final cardHeight = cardWidth * 1.42 + (showMeta ? 48 : 32);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SectionHeader(
            title,
            action: onAction == null
                ? null
                : (actionLabel ?? context.tr('action_see_all')),
            onAction: onAction,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: cardHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: padding,
            itemCount: items.length,
            clipBehavior: Clip.none,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) => PosterCard(
              items[index],
              width: cardWidth,
              rank: showRank ? index + 1 : null,
              showMeta: showMeta,
              onTap: () => onTapItem?.call(items[index]),
            ),
          ),
        ),
      ],
    );
  }
}
