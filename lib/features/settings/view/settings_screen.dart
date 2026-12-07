import 'package:anilist/core/config/app_info.dart';
import 'package:anilist/core/theme/app_theme.dart';
import 'package:anilist/shared/utils/links.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

/// Guest-mode settings. Nothing here is stored: there is no account and no
/// preference file, so the screen says that plainly instead of pretending.
///
/// A bottom-nav branch, so it never adds its own navigation bar.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  /// Session-only label; picking a language never writes to storage.
  String _languageCode = 'id';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          children: [
            const Text(
              'Settings',
              style: TextStyle(
                fontSize: 26,
                height: 1.1,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.4,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Mode tamu · tidak ada data yang disimpan',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                height: 1.3,
                fontWeight: FontWeight.w600,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 18),
            const _GuestCard(),
            const SizedBox(height: 22),
            _group('TAMPILAN', [
              const _SettingRow(
                icon: Icons.dark_mode_rounded,
                label: 'Tema',
                value: 'Gelap',
              ),
              _SettingRow(
                icon: Icons.translate_rounded,
                label: 'Bahasa',
                value: _languageCode == 'en'
                    ? 'English (EN)'
                    : 'Indonesia (ID)',
                valueChip: true,
                onTap: _pickLanguage,
              ),
            ]),
            const SizedBox(height: 18),
            _group('KONTEN', [
              const _SettingRow(
                icon: Icons.visibility_off_rounded,
                label: 'Sembunyikan judul dewasa',
                trailing: _StaticSwitch(),
              ),
              const _SettingRow(
                icon: Icons.dns_rounded,
                label: 'Sumber data',
                value: 'Tenrai API',
              ),
            ]),
            const SizedBox(height: 18),
            _group('TENTANG', [
              _SettingRow(
                icon: Icons.info_outline_rounded,
                label: 'Versi',
                value: AppInfo.fullVersion,
              ),
              _SettingRow(
                icon: Icons.description_outlined,
                label: 'Lisensi open source',
                onTap: () => openExternal('https://pub.dev'),
              ),
              _SettingRow(
                icon: Icons.policy_rounded,
                label: 'Syarat & privasi',
                onTap: () => openExternal('https://tenrai.org/terms'),
              ),
            ]),
            const SizedBox(height: 20),
            const Text(
              'Anilist tidak berafiliasi dengan MyAnimeList. '
              'Data milik pemiliknya masing-masing.',
              textAlign: TextAlign.center,
              maxLines: 2,
              style: TextStyle(
                fontSize: 9,
                height: 1.6,
                fontWeight: FontWeight.w500,
                color: AppColors.dim,
              ),
            ),
            const SizedBox(height: 110),
          ],
        ),
      ),
    );
  }

  /// Uppercase section label + a surface card holding the rows.
  Widget _group(String label, List<Widget> rows) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              height: 1.2,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.7,
              color: AppColors.muted,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Column(
              children: [
                for (var i = 0; i < rows.length; i++) ...[
                  if (i > 0)
                    Padding(
                      padding: const EdgeInsets.only(left: 54),
                      child: Container(height: 1, color: AppColors.border),
                    ),
                  rows[i],
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pickLanguage() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _LanguageSheet(
        current: _languageCode,
        bottomInset: MediaQuery.viewInsetsOf(sheetContext).bottom,
      ),
    );

    if (picked == null || !mounted) return;

    // Best effort only: the app copy is Indonesian and the choice is not
    // persisted, so a missing localisation setup must never crash the screen.
    var switched = false;
    try {
      final localization = EasyLocalization.of(context);
      if (localization != null) {
        await localization.setLocale(Locale(picked));
        switched = true;
      }
    } catch (_) {
      switched = false;
    }

    if (!mounted) return;
    if (switched) setState(() => _languageCode = picked);
  }
}

// ---------------------------------------------------------------------------
// Guest notice
// ---------------------------------------------------------------------------

class _GuestCard extends StatelessWidget {
  const _GuestCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.primary),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.bg,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.shield_rounded,
              size: 19,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tanpa akun, tanpa data',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.25,
                    fontWeight: FontWeight.w900,
                    color: AppColors.ink,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Semua yang kamu lihat dibaca langsung dari katalog.',
                  maxLines: 2,
                  style: TextStyle(
                    fontSize: 10,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Rows
// ---------------------------------------------------------------------------

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.icon,
    required this.label,
    this.value,
    this.valueChip = false,
    this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final String? value;
  final bool valueChip;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final row = Container(
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 16, color: AppColors.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                height: 1.2,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (trailing != null)
            trailing!
          else ...[
            if (value != null)
              if (valueChip)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    value!,
                    style: const TextStyle(
                      fontSize: 10,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                )
              else
                Text(
                  value!,
                  style: const TextStyle(
                    fontSize: 10.5,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                    color: AppColors.muted,
                  ),
                ),
            if (onTap != null)
              const Icon(
                Icons.chevron_right_rounded,
                size: 15,
                color: AppColors.dim,
              ),
          ],
        ],
      ),
    );

    if (onTap == null) return row;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: row,
    );
  }
}

/// Real Switch with a no-op callback: the filter is always on and there is no
/// preference to flip, so it renders in a calm, disabled-looking palette.
class _StaticSwitch extends StatelessWidget {
  const _StaticSwitch();

  @override
  Widget build(BuildContext context) {
    return SwitchTheme(
      data: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(AppColors.muted),
        trackColor: const WidgetStatePropertyAll(AppColors.primarySoft),
        trackOutlineColor: const WidgetStatePropertyAll(AppColors.primaryDeep),
      ),
      child: Transform.scale(
        scale: 0.8,
        child: Switch(
          value: true,
          onChanged: (_) {},
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Language sheet
// ---------------------------------------------------------------------------

class _LanguageSheet extends StatelessWidget {
  const _LanguageSheet({required this.current, required this.bottomInset});

  final String current;
  final double bottomInset;

  static const _options = <(String, String)>[
    ('id', 'Bahasa Indonesia'),
    ('en', 'English'),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.sheet),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.surfaceHigh,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Bahasa',
              style: TextStyle(
                fontSize: 15,
                height: 1.2,
                fontWeight: FontWeight.w900,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 3),
            const Text(
              'Hanya berlaku selama aplikasi terbuka, tidak disimpan.',
              style: TextStyle(
                fontSize: 9.5,
                height: 1.4,
                fontWeight: FontWeight.w600,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 10),
            for (final option in _options)
              GestureDetector(
                onTap: () => Navigator.of(context).pop(option.$1),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  height: 46,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  margin: const EdgeInsets.only(bottom: 6),
                  decoration: BoxDecoration(
                    color: option.$1 == current
                        ? AppColors.primarySoft
                        : AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: option.$1 == current
                          ? AppColors.primary
                          : AppColors.border,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          option.$2,
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.2,
                            fontWeight: FontWeight.w800,
                            color: option.$1 == current
                                ? AppColors.primary
                                : AppColors.ink,
                          ),
                        ),
                      ),
                      if (option.$1 == current)
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 17,
                          color: AppColors.primary,
                        ),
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
