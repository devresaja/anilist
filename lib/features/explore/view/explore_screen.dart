import 'package:anilist/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Placeholder — replaced by the Explore feature implementation.
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Center(
          child: Text('Explore', style: TextStyle(color: AppColors.ink)),
        ),
      ),
    );
  }
}
