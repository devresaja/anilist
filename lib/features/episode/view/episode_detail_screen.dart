import 'package:anilist/core/theme/app_theme.dart';
import 'package:anilist/data/repositories/anime_repository.dart';
import 'package:anilist/features/episode/viewmodel/episode_detail_viewmodel.dart';
import 'package:anilist/shared/utils/links.dart';
import 'package:anilist/shared/utils/weekday.dart';
import 'package:anilist/shared/widgets/expandable_text.dart';
import 'package:anilist/shared/widgets/net_image.dart';
import 'package:anilist/shared/widgets/score_pill.dart';
import 'package:anilist/shared/widgets/state_views.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

/// One episode, read from `/anime/{id}/episodes/{episode}`: still art, air
/// date, runtime, audience score and synopsis.
class EpisodeDetailScreen extends StatelessWidget {
  const EpisodeDetailScreen({
    super.key,
    required this.animeId,
    required this.episode,
    this.animeTitle,
    this.cover,
  });

  final int animeId;
  final int episode;
  final String? animeTitle;
  final String? cover;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) =>
          EpisodeDetailViewModel(ctx.read<AnimeRepository>(), animeId, episode)
            ..load(),
      child: _EpisodeDetailView(animeTitle: animeTitle, cover: cover),
    );
  }
}

class _EpisodeDetailView extends StatefulWidget {
  const _EpisodeDetailView({this.animeTitle, this.cover});

  final String? animeTitle;
  final String? cover;

  @override
  State<_EpisodeDetailView> createState() => _EpisodeDetailViewState();
}

class _EpisodeDetailViewState extends State<_EpisodeDetailView> {
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EpisodeDetailViewModel>();
    final detail = vm.detail;

    if (detail == null) {
      return Scaffold(
        backgroundColor: AppColors.bg,
        body: SafeArea(
          child: Stack(
            children: [
              if (vm.error != null)
                Center(
                  child: StateViews.error(
                    vm.error!,
                    onRetry: () =>
                        context.read<EpisodeDetailViewModel>().load(),
                  ),
                )
              else
                StateViews.loading(label: context.tr('state_loading_episode')),
              Positioned(
                top: 6,
                left: 12,
                child: _CircleButton(
                  icon: Icons.arrow_back_rounded,
                  onTap: () => context.pop(),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final still = detail.imageUrl ?? widget.cover ?? '';

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            stretch: true,
            backgroundColor: AppColors.bg,
            leading: Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Center(
                child: _CircleButton(
                  icon: Icons.arrow_back_rounded,
                  onTap: () => context.pop(),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: _Still(still: still),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr(
                      'episode_badge',
                      namedArgs: {
                        'number': detail.number.toString().padLeft(2, '0'),
                      },
                    ),
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    detail.title,
                    style: const TextStyle(
                      fontSize: 22,
                      height: 1.2,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.4,
                      color: AppColors.ink,
                    ),
                  ),
                  if ((detail.titleRomanji ?? '').isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      detail.titleRomanji!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.5,
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                  if ((widget.animeTitle ?? '').isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      widget.animeTitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (detail.score != null && detail.score! > 0)
                        ScorePill(detail.score, onDark: false),
                      if (detail.aired != null)
                        _Badge(
                          icon: Icons.event_rounded,
                          label: _formatAired(detail.aired!),
                        ),
                      if (detail.durationLabel != null)
                        _Badge(
                          icon: Icons.schedule_rounded,
                          label: detail.durationLabel!,
                        ),
                      if (detail.filler)
                        _Badge(
                          icon: Icons.auto_awesome_rounded,
                          label: context.tr('episode_filler'),
                          tone: AppColors.gold,
                        ),
                      if (detail.recap)
                        _Badge(
                          icon: Icons.replay_rounded,
                          label: context.tr('episode_recap'),
                          tone: AppColors.primary,
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if ((detail.synopsis ?? '').isNotEmpty) ...[
                    Text(
                      context.tr('label_synopsis'),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 5),
                    ExpandableText(detail.synopsis!, maxLines: 4),
                  ] else
                    Text(
                      context.tr('episode_no_synopsis'),
                      style: const TextStyle(
                        fontSize: 10.5,
                        height: 1.5,
                        fontWeight: FontWeight.w500,
                        color: AppColors.muted,
                      ),
                    ),
                  if ((detail.url ?? '').isNotEmpty) ...[
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 44,
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => openExternal(detail.url!),
                        icon: const Icon(Icons.open_in_new_rounded, size: 16),
                        label: Text(context.tr('action_open_mal')),
                      ),
                    ),
                  ],
                  SizedBox(height: 24 + MediaQuery.paddingOf(context).bottom),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Still extends StatelessWidget {
  const _Still({required this.still});

  final String still;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        NetImage(still, fit: BoxFit.cover),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0x99121314),
                Color(0x10121314),
                Color(0xD9121314),
                AppColors.bg,
              ],
              stops: [0, 0.28, 0.72, 1],
            ),
          ),
        ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.icon,
    required this.label,
    this.tone = AppColors.muted,
  });

  final IconData icon;
  final String label;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: tone),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              color: tone,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: const Color(0xFF0B0C0D),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, size: 18, color: AppColors.ink),
      ),
    );
  }
}

/// `1999-10-20T00:00:00+00:00` -> `20 Okt 1999`.
String _formatAired(String iso) {
  final date = DateTime.tryParse(iso)?.toLocal();
  if (date == null) return iso;
  return '${date.day} ${shortMonth(date.month)} ${date.year}';
}
