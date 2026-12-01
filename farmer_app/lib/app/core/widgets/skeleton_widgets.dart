import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'shimmer_loader.dart';

/// Pre-built skeleton loader widgets for Dharma Kendra.
///
/// Complies with `docs/08-ui-system/design_system.md`:
/// - Canvas: Pure White `#FFFFFF` canvas
/// - Shimmer sweep: 1500ms neutral cool gray gradient
/// - Standard DharmaCard layout: 24px radius, 20px padding, 1dp subtle border, 0 elevation
/// - Touch & Component sizes: 48dp/56dp targets, search bar 56dp/18px radius

/// Base neutral fill color for skeleton blocks.
const Color _kSkeletonBaseFill = Color(0xFFEEEEF2);

/// A single skeleton bar (text placeholder line).
class SkeletonBar extends StatelessWidget {
  final double width;
  final double height;
  final double radius;
  final Color? color;

  const SkeletonBar({
    super.key,
    this.width = double.infinity,
    this.height = 14,
    this.radius = 7,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ShimmerLoader(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: color ?? _kSkeletonBaseFill,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}

/// A circular skeleton (avatar placeholder, 48dp target).
class SkeletonCircle extends StatelessWidget {
  final double size;
  final Color? color;

  const SkeletonCircle({
    super.key,
    this.size = 48,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ShimmerLoader(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color ?? _kSkeletonBaseFill,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

/// A rectangular skeleton (image/block placeholder).
class SkeletonBox extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;
  final Color? color;

  const SkeletonBox({
    super.key,
    this.width,
    this.height = 120,
    this.radius = 16,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ShimmerLoader(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: color ?? _kSkeletonBaseFill,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}

/// A search bar skeleton matching DharmaSearchBar (56dp height, 18px radius).
class SkeletonSearchBar extends StatelessWidget {
  final EdgeInsetsGeometry? margin;

  const SkeletonSearchBar({
    super.key,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return ShimmerLoader(
      child: Container(
        height: 56,
        margin: margin ??
            const EdgeInsets.symmetric(
              horizontal: AppSpacing.horizontalPadding,
              vertical: 8,
            ),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppRadius.searchBar),
          border: Border.all(
            color: AppColors.border.withValues(alpha: 0.5),
            width: 1.0,
          ),
        ),
        child: const Row(
          children: [
            SkeletonCircle(size: 24),
            SizedBox(width: 12),
            SkeletonBar(width: 140, height: 16),
          ],
        ),
      ),
    );
  }
}

/// A list tile skeleton (avatar + 2 text lines).
class SkeletonListTile extends StatelessWidget {
  final bool showTrailing;
  final EdgeInsetsGeometry? padding;

  const SkeletonListTile({
    super.key,
    this.showTrailing = false,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return ShimmerLoader(
      child: Padding(
        padding: padding ??
            const EdgeInsets.symmetric(
              horizontal: AppSpacing.horizontalPadding,
              vertical: 12,
            ),
        child: Row(
          children: [
            const SkeletonCircle(size: 48),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  SkeletonBar(width: 140, height: 16),
                  SizedBox(height: 8),
                  SkeletonBar(width: 200, height: 12),
                ],
              ),
            ),
            if (showTrailing) ...[
              const SizedBox(width: 12),
              const SkeletonBar(width: 48, height: 24, radius: 12),
            ],
          ],
        ),
      ),
    );
  }
}

/// A standard DharmaCard skeleton (24px radius, 20px padding, 1dp border, pure white).
class SkeletonCard extends StatelessWidget {
  final double? imageHeight;
  final bool showAvatar;
  final EdgeInsetsGeometry? margin;

  const SkeletonCard({
    super.key,
    this.imageHeight,
    this.showAvatar = false,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return ShimmerLoader(
      child: Container(
        margin: margin ??
            const EdgeInsets.symmetric(
              horizontal: AppSpacing.horizontalPadding,
              vertical: 8,
            ),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(
            color: AppColors.border.withValues(alpha: 0.5),
            width: 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (imageHeight != null) ...[
              SkeletonBox(
                width: double.infinity,
                height: imageHeight!,
                radius: 16,
              ),
              const SizedBox(height: 16),
            ],
            if (showAvatar) ...[
              const Row(
                children: [
                  SkeletonCircle(size: 36),
                  SizedBox(width: 12),
                  SkeletonBar(width: 120, height: 14),
                ],
              ),
              const SizedBox(height: 12),
            ],
            const SkeletonBar(width: double.infinity, height: 18),
            const SizedBox(height: 10),
            const SkeletonBar(width: 220, height: 14),
            const SizedBox(height: 8),
            const SkeletonBar(width: 150, height: 12),
          ],
        ),
      ),
    );
  }
}

/// A feature block skeleton matching DharmaFeatureBlock (24px radius, icon + title + arrow).
class SkeletonFeatureBlock extends StatelessWidget {
  final EdgeInsetsGeometry? margin;

  const SkeletonFeatureBlock({
    super.key,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return ShimmerLoader(
      child: Container(
        margin: margin ??
            const EdgeInsets.symmetric(
              horizontal: AppSpacing.horizontalPadding,
              vertical: 6,
            ),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(
            color: AppColors.border.withValues(alpha: 0.5),
            width: 1.0,
          ),
        ),
        child: const Row(
          children: [
            SkeletonBox(width: 48, height: 48, radius: 14),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  SkeletonBar(width: 140, height: 16),
                  SizedBox(height: 6),
                  SkeletonBar(width: 200, height: 12),
                ],
              ),
            ),
            SizedBox(width: 8),
            SkeletonBar(width: 16, height: 16, radius: 4),
          ],
        ),
      ),
    );
  }
}

/// A 2-column grid skeleton with standard 24px radius cards.
class SkeletonGrid extends StatelessWidget {
  final int itemCount;
  final double spacing;

  const SkeletonGrid({
    super.key,
    this.itemCount = 4,
    this.spacing = 16,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth =
        (screenWidth - (AppSpacing.horizontalPadding * 2) - spacing) / 2;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.horizontalPadding,
        vertical: 12,
      ),
      child: Wrap(
        spacing: spacing,
        runSpacing: spacing,
        children: List.generate(
          itemCount,
          (_) => SizedBox(
            width: cardWidth,
            child: const SkeletonCard(
              margin: EdgeInsets.zero,
              imageHeight: 100,
            ),
          ),
        ),
      ),
    );
  }
}

/// A full-page search-first skeleton for major discovery feeds and screens.
/// Replaces all full-page CircularProgressIndicator spinners.
class SkeletonPage extends StatelessWidget {
  final int itemCount;
  final bool showSearchBar;

  const SkeletonPage({
    super.key,
    this.itemCount = 5,
    this.showSearchBar = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      child: Column(
        children: [
          if (showSearchBar) const SkeletonSearchBar(),
          Expanded(
            child: ListView.builder(
              physics: const NeverScrollableScrollPhysics(),
              itemCount: itemCount,
              itemBuilder: (_, __) => const SkeletonCard(),
            ),
          ),
        ],
      ),
    );
  }
}

/// A feed skeleton for cards and updates.
class SkeletonFeed extends StatelessWidget {
  final int itemCount;

  const SkeletonFeed({
    super.key,
    this.itemCount = 3,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: itemCount,
      itemBuilder: (_, __) => const SkeletonCard(showAvatar: true),
    );
  }
}

/// A dashboard skeleton matching Google Wallet style feature blocks.
class SkeletonDashboard extends StatelessWidget {
  final int blockCount;

  const SkeletonDashboard({
    super.key,
    this.blockCount = 4,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.horizontalPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBar(width: 180, height: 24),
                SizedBox(height: 8),
                SkeletonBar(width: 120, height: 14),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(
            blockCount,
            (_) => const SkeletonFeatureBlock(),
          ),
        ],
      ),
    );
  }
}
