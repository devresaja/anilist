import 'package:anilist/core/theme/app_theme.dart';
import 'package:anilist/data/models/anime.dart';
import 'package:anilist/data/repositories/anime_repository.dart';
import 'package:anilist/features/search/model/search_filters.dart';
import 'package:anilist/shared/widgets/app_chip.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Bottom sheet with the catalogue filters (type, status, year, score, genre).
///
/// Returns the chosen [SearchFilters] when the sticky footer is pressed, or
/// `null` when the sheet is dismissed.
class FilterSheet extends StatefulWidget {
  const FilterSheet({
    super.key,
    required this.initial,
    required this.total,
    required this.genres,
  });

  final SearchFilters initial;
  final int total;
  final List<Genre> genres;

  /// API value -> localization key. Labels are resolved at build time so the
  /// chips follow the active language.
  static const Map<String, String> types = <String, String>{
    'tv': 'filter_type_tv',
    'movie': 'filter_type_movie',
    'ova': 'filter_type_ova',
    'ona': 'filter_type_ona',
    'special': 'filter_type_special',
  };

  static const Map<String, String> statuses = <String, String>{
    'airing': 'filter_status_airing',
    'complete': 'filter_status_complete',
    'upcoming': 'filter_status_upcoming',
  };

  /// Year -> optional label key; null means "just print the year".
  static const Map<int, String?> years = <int, String?>{
    2026: null,
    2025: null,
    2024: null,
    2023: null,
    2022: 'filter_year_older',
  };

  static Future<SearchFilters?> show(
    BuildContext context, {
    required SearchFilters initial,
    required int total,
    required List<Genre> genres,
  }) {
    return showModalBottomSheet<SearchFilters>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.62),
      builder: (_) =>
          FilterSheet(initial: initial, total: total, genres: genres),
    );
  }

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late SearchFilters _draft;
  late List<Genre> _genres;

  @override
  void initState() {
    super.initState();
    _draft = widget.initial;
    _genres = widget.genres;
    if (_genres.isEmpty) _loadGenres();
  }

  Future<void> _loadGenres() async {
    try {
      final list = await context.read<AnimeRepository>().genres();
      if (!mounted) return;
      setState(() => _genres = list);
    } catch (_) {
      // The genre group is optional; the rest of the sheet still works.
    }
  }

  void _reset() => setState(() => _draft = SearchFilters.none);

  void _toggleGenre(int id) {
    final ids = List<int>.of(_draft.genreIds);
    if (!ids.remove(id)) ids.add(id);
    setState(() => _draft = _draft.copyWith(genreIds: ids));
  }

  String get _ctaLabel => widget.total > 0
      ? context.tr(
          'filter_show_results',
          namedArgs: {'count': '${widget.total}'},
        )
      : context.tr('filter_apply');

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
        child: Container(
          margin: const EdgeInsets.all(12),
          constraints: BoxConstraints(maxHeight: media.size.height * 0.84),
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
                padding: const EdgeInsets.fromLTRB(20, 10, 10, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.tr('filter_title'),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _reset,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.muted,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        minimumSize: const Size(0, 34),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        context.tr('filter_reset'),
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 2, 20, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _group(
                        context.tr('filter_type'),
                        _wrap(
                          FilterSheet.types.entries.map((entry) {
                            final active = _draft.type == entry.key;
                            return AppChip(
                              entry.value.tr(),
                              comfortable: true,
                              active: active,
                              onTap: () => setState(
                                () => _draft = _draft.copyWith(
                                  type: active ? null : entry.key,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      _group(
                        context.tr('filter_status'),
                        _wrap(
                          FilterSheet.statuses.entries.map((entry) {
                            final active = _draft.status == entry.key;
                            return AppChip(
                              entry.value.tr(),
                              comfortable: true,
                              active: active,
                              onTap: () => setState(
                                () => _draft = _draft.copyWith(
                                  status: active ? null : entry.key,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      _group(
                        context.tr('filter_year'),
                        _wrap(
                          FilterSheet.years.entries.map((entry) {
                            final active = _draft.year == entry.key;
                            return AppChip(
                              entry.value?.tr() ?? '${entry.key}',
                              comfortable: true,
                              active: active,
                              onTap: () => setState(
                                () => _draft = _draft.copyWith(
                                  year: active ? null : entry.key,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      _group(context.tr('filter_min_score'), _scoreSlider()),
                      _group(context.tr('filter_genre'), _genreChips()),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
                child: SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(_draft),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: const Color(0xFF08100F),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                    ),
                    child: Text(
                      _ctaLabel,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _group(String title, Widget child) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.4,
              color: AppColors.dim,
            ),
          ),
          const SizedBox(height: 9),
          child,
        ],
      ),
    );
  }

  Widget _wrap(List<Widget> children) =>
      Wrap(spacing: 8, runSpacing: 8, children: children);

  Widget _scoreSlider() {
    final value = _draft.minScore ?? 0;
    return Row(
      children: [
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: AppColors.surfaceHigh,
              thumbColor: AppColors.primary,
              overlayColor: AppColors.primary.withValues(alpha: 0.14),
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
            ),
            child: Slider(
              value: value.clamp(0.0, 10.0).toDouble(),
              max: 10,
              divisions: 20,
              label: value.toStringAsFixed(1),
              onChanged: (next) => setState(
                () =>
                    _draft = _draft.copyWith(minScore: next <= 0 ? null : next),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 44,
          child: Text(
            value <= 0 ? '—' : value.toStringAsFixed(1),
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _genreChips() {
    if (_genres.isEmpty) {
      return const Text(
        'Genre belum tersedia.',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.muted,
        ),
      );
    }
    return _wrap(
      _genres.map((genre) {
        return AppChip(
          genre.name,
          comfortable: true,
          active: _draft.genreIds.contains(genre.id),
          onTap: () => _toggleGenre(genre.id),
        );
      }).toList(),
    );
  }
}
