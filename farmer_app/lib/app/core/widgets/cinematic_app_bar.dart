import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CinematicSliverAppBar extends StatelessWidget {
  final String title;
  final Widget? background;
  final List<Widget>? trailing;

  const CinematicSliverAppBar({
    super.key,
    required this.title,
    this.background,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    // Cinematic effects removed for Radical Sacred Minimalism.
    // Behaving like a standard, flat SliverAppBar.
    return SliverAppBar(
      title: Text(
        title,
        style: AppTheme.headlineStyle.copyWith(
          fontSize: 24,
          fontWeight: FontWeight.w500,
        ),
      ),
      actions: trailing,
      floating: false,
      pinned: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      surfaceTintColor: Colors.transparent,
    );
  }
}
