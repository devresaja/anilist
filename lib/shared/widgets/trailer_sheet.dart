import 'package:anilist/core/theme/app_theme.dart';
import 'package:anilist/data/models/anime.dart';
import 'package:anilist/shared/utils/links.dart';
import 'package:anilist/shared/widgets/net_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:youtube_player/youtube_player.dart';

/// In-app trailer player.
///
/// Anilist still never plays episodes — the only video it can show is the
/// official YouTube trailer, so this sheet embeds the player and keeps the
/// "open on YouTube" escape hatch underneath.
class TrailerSheet extends StatefulWidget {
  const TrailerSheet({super.key, required this.anime, this.bottomOffset = 0});

  final Anime anime;

  /// Extra space below the sheet so it clears the floating bottom navigation
  /// when opened from a tab.
  final double bottomOffset;

  static Future<void> show(
    BuildContext context,
    Anime anime, {
    double bottomOffset = 0,
  }) {
    // The root navigator keeps the modal barrier above the floating bottom
    // navigation, so the tab bar cannot be tapped while the sheet is open.
    if ((anime.trailer?.youtubeId ?? '').isEmpty) {
      return showModalBottomSheet<void>(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        useRootNavigator: true,
        builder: (_) =>
            _NoTrailerSheet(anime: anime, bottomOffset: bottomOffset),
      );
    }
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: (_) => TrailerSheet(anime: anime, bottomOffset: bottomOffset),
    );
  }

  @override
  State<TrailerSheet> createState() => _TrailerSheetState();
}

class _TrailerSheetState extends State<TrailerSheet> {
  late final YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController.fromVideoId(
      videoId: widget.anime.trailer!.youtubeId!,
      autoPlay: true,
      params: const YoutubePlayerParams(
        showFullscreenButton: true,
        enableCaption: true,
        strictRelatedVideos: true,
      ),
    );
  }

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final anime = widget.anime;

    return Padding(
      padding: EdgeInsets.only(bottom: widget.bottomOffset),
      child: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.sheet),
            border: Border.all(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: YoutubePlayer(controller: _controller),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      anime.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.25,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      context.tr('trailer_official'),
                      style: const TextStyle(
                        fontSize: 9.5,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                        color: AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 44,
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => openExternal(anime.trailer?.url),
                        icon: const Icon(Icons.north_east_rounded, size: 16),
                        label: Text(context.tr('action_open_youtube')),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      context.tr('trailer_disclaimer'),
                      style: const TextStyle(
                        fontSize: 9,
                        height: 1.45,
                        fontWeight: FontWeight.w600,
                        color: AppColors.dim,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shown when the catalogue has no trailer for this title.
class _NoTrailerSheet extends StatelessWidget {
  const _NoTrailerSheet({required this.anime, this.bottomOffset = 0});

  final Anime anime;
  final double bottomOffset;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottomOffset),
      child: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.sheet),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 96,
                    height: 56,
                    child: NetImage(
                      anime.backdrop,
                      fallbackUrl: anime.backdropFallback,
                      radius: 10,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      anime.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.25,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                context.tr('trailer_none'),
                style: const TextStyle(
                  fontSize: 11,
                  height: 1.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 44,
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => openExternal(
                    'https://www.youtube.com/results?search_query=${Uri.encodeQueryComponent('${anime.title} trailer')}',
                  ),
                  child: Text(context.tr('trailer_search_youtube')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
