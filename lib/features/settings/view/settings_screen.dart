import 'package:anilist/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Placeholder — replaced by the settings implementation.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Center(
          child: Text('Settings', style: TextStyle(color: AppColors.ink)),
        ),
      ),
    );
  }
}
