import 'package:anilist/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Placeholder — replaced by the search implementation.
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Center(
          child:
              Text(initialQuery, style: const TextStyle(color: AppColors.ink)),
        ),
      ),
    );
  }
}
