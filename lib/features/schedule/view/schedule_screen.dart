import 'package:anilist/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Placeholder — replaced by the schedule implementation.
class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Center(
          child: Text('Schedule', style: TextStyle(color: AppColors.ink)),
        ),
      ),
    );
  }
}
