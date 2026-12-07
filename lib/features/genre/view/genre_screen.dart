import 'package:anilist/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Placeholder — replaced by the genre results implementation.
class GenreScreen extends StatelessWidget {
  const GenreScreen({
    super.key,
    required this.genreId,
    required this.genreName,
  });

  final int genreId;
  final String genreName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Center(
          child: Text(genreName, style: const TextStyle(color: AppColors.ink)),
        ),
      ),
    );
  }
}
