import 'package:anilist/core/theme/app_theme.dart';
import 'package:anilist/data/models/anime_content.dart';
import 'package:anilist/shared/widgets/net_image.dart';
import 'package:anilist/shared/widgets/section_header.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

/// Horizontal artwork strip with a fullscreen, zoomable viewer.
class GallerySection extends StatelessWidget {
  const GallerySection({super.key, required this.pictures});

  final List<AnimePicture> pictures;

  @override
  Widget build(BuildContext context) {
    if (pictures.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          context.tr('detail_gallery'),
          action: pictures.length > 4 ? context.tr('action_see_all') : null,
          onAction: pictures.length > 4
              ? () => showGalleryViewer(context, pictures)
              : null,
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 84,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(right: 8),
            itemCount: pictures.length > 8 ? 8 : pictures.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final picture = pictures[index];
              return GestureDetector(
                onTap: () =>
                    showGalleryViewer(context, pictures, initialIndex: index),
                child: SizedBox(
                  width: 148,
                  child: NetImage(
                    picture.full,
                    radius: AppRadius.card,
                    fit: BoxFit.cover,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

Future<void> showGalleryViewer(
  BuildContext context,
  List<AnimePicture> pictures, {
  int initialIndex = 0,
}) {
  return showDialog<void>(
    context: context,
    useRootNavigator: true,
    barrierColor: Colors.black,
    builder: (_) =>
        _GalleryViewer(pictures: pictures, initialIndex: initialIndex),
  );
}

class _GalleryViewer extends StatefulWidget {
  const _GalleryViewer({required this.pictures, required this.initialIndex});

  final List<AnimePicture> pictures;
  final int initialIndex;

  @override
  State<_GalleryViewer> createState() => _GalleryViewerState();
}

class _GalleryViewerState extends State<_GalleryViewer> {
  late final PageController _controller;
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _controller = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.zero,
      backgroundColor: Colors.black,
      child: SizedBox.expand(
        child: Stack(
          children: [
            PageView.builder(
              controller: _controller,
              itemCount: widget.pictures.length,
              onPageChanged: (index) => setState(() => _index = index),
              itemBuilder: (context, index) => InteractiveViewer(
                minScale: 1,
                maxScale: 4,
                child: Center(
                  child: NetImage(
                    widget.pictures[index].full,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            Positioned(
              top: MediaQuery.paddingOf(context).top + 8,
              right: 12,
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xB30B0C0D),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.paddingOf(context).bottom + 18,
              child: Center(
                child: Text(
                  '${_index + 1} / ${widget.pictures.length}',
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
