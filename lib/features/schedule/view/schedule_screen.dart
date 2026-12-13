import 'package:anilist/core/router/app_router.dart';
import 'package:anilist/core/theme/app_theme.dart';
import 'package:anilist/data/models/anime.dart';
import 'package:anilist/data/repositories/anime_repository.dart';
import 'package:anilist/features/schedule/viewmodel/schedule_viewmodel.dart';
import 'package:anilist/shared/utils/weekday.dart';
import 'package:anilist/shared/widgets/net_image.dart';
import 'package:anilist/shared/widgets/score_pill.dart';
import 'package:anilist/shared/widgets/state_views.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

/// Weekly broadcast plan. A bottom-nav branch, so it never adds its own
/// navigation bar — the shell renders the floating pill.
class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => ScheduleViewModel(ctx.read<AnimeRepository>())..load(),
      child: const _ScheduleView(),
    );
  }
}

class _ScheduleView extends StatelessWidget {
  const _ScheduleView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ScheduleViewModel>();
    final subtitle = vm.loading || (vm.error != null && vm.raw.isEmpty)
        ? context.tr('schedule_subtitle_default')
        : vm.subtitle;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('schedule_title'),
                    style: const TextStyle(
                      fontSize: 26,
                      height: 1.1,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.4,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.5,
                      height: 1.3,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _WeekStrip(vm: vm),
            const SizedBox(height: 14),
            Expanded(
              child: vm.loading
                  ? const _ScheduleSkeleton()
                  : _ScheduleBody(vm: vm),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Week strip
// ---------------------------------------------------------------------------

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.vm});

  final ScheduleViewModel vm;

  @override
  Widget build(BuildContext context) {
    if (vm.loading) return const _WeekStripSkeleton();

    final days = vm.weekDays;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // 44 wide when there is room, narrower on small screens so the
          // seven cells never overflow.
          final cellWidth = ((constraints.maxWidth - 24) / 7)
              .clamp(30.0, 44.0)
              .toDouble();
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < days.length; i++)
                _DayCell(
                  label: shortDay(days[i].weekday),
                  date: days[i],
                  width: cellWidth,
                  active: i == vm.selectedDayIndex,
                  onTap: () => vm.selectDay(i),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.label,
    required this.date,
    required this.width,
    required this.active,
    required this.onTap,
  });

  final String label;
  final DateTime date;
  final double width;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const dark = Color(0xFF08100F);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        width: width,
        height: 58,
        decoration: BoxDecoration(
          color: active ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: active ? null : Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 8.5,
                height: 1,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
                color: active ? dark.withValues(alpha: 0.7) : AppColors.muted,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              '${date.day}',
              style: TextStyle(
                fontSize: 15,
                height: 1,
                fontWeight: FontWeight.w900,
                color: active ? dark : AppColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekStripSkeleton extends StatelessWidget {
  const _WeekStripSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          for (var i = 0; i < 7; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: Container(
                height: 58,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Body
// ---------------------------------------------------------------------------

class _ScheduleBody extends StatelessWidget {
  const _ScheduleBody({required this.vm});

  final ScheduleViewModel vm;

  @override
  Widget build(BuildContext context) {
    if (vm.error != null && vm.raw.isEmpty) {
      return Center(
        child: StateViews.error(
          vm.error!,
          onRetry: () => context.read<ScheduleViewModel>().load(),
        ),
      );
    }

    final entries = vm.dayEntries;
    if (entries.isEmpty) {
      return _refreshable(
        children: [
          StateViews.empty(
            context.tr('schedule_empty'),
            icon: Icons.event_busy_rounded,
          ),
          const SizedBox(height: 110),
        ],
      );
    }

    final live = vm.liveEntry;
    return _refreshable(
      children: [
        if (live != null) _LiveCard(entry: live),
        for (final entry in entries)
          if (!identical(entry, live)) _ScheduleRow(entry: entry),
        const SizedBox(height: 110),
      ],
    );
  }

  Widget _refreshable({required List<Widget> children}) {
    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      onRefresh: vm.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 2, 20, 0),
        children: children,
      ),
    );
  }
}

class _LiveCard extends StatelessWidget {
  const _LiveCard({required this.entry});

  final ScheduleEntry entry;

  @override
  Widget build(BuildContext context) {
    final time = entry.time ?? '—';
    final eps = context.tr(
      'schedule_eps',
      namedArgs: {'count': '${entry.episode ?? '—'}'},
    );
    final meta = '${entry.anime.type ?? 'TV'} · $eps';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: () => context.push(AppRoutes.anime(entry.anime.id)),
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 40,
                height: 54,
                child: NetImage(entry.anime.cover, radius: 10),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          context.tr('schedule_live'),
                          style: const TextStyle(
                            fontSize: 8.5,
                            height: 1.1,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'JST $time',
                          style: const TextStyle(
                            fontSize: 8.5,
                            height: 1.1,
                            fontWeight: FontWeight.w700,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      entry.anime.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.25,
                        fontWeight: FontWeight.w900,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 9,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScheduleRow extends StatelessWidget {
  const _ScheduleRow({required this.entry});

  final ScheduleEntry entry;

  @override
  Widget build(BuildContext context) {
    final time = entry.time ?? '—';
    final eps = context.tr(
      'schedule_eps',
      namedArgs: {'count': '${entry.episode ?? '—'}'},
    );
    final meta = '${entry.anime.type ?? 'TV'} · $eps';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        onTap: () => context.push(AppRoutes.anime(entry.anime.id)),
        behavior: HitTestBehavior.opaque,
        child: Row(
          children: [
            SizedBox(
              width: 42,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    time,
                    style: const TextStyle(
                      fontSize: 10.5,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'JST',
                    style: TextStyle(
                      fontSize: 7.5,
                      height: 1,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      color: AppColors.dim,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 2,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(1),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 38,
                      height: 50,
                      child: NetImage(entry.anime.cover, radius: 9),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.anime.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              height: 1.25,
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            meta,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 9,
                              height: 1.2,
                              fontWeight: FontWeight.w600,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    ScorePill(entry.anime.score, compact: true),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScheduleSkeleton extends StatelessWidget {
  const _ScheduleSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 2, 20, 0),
      children: [
        for (var i = 0; i < 5; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 10,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 12),
                Container(width: 2, height: 36, color: AppColors.border),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    height: 66,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 110),
      ],
    );
  }
}
