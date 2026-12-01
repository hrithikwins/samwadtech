import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'cinematic_app_bar.dart';

class ModuleAction {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool isPrimary;

  const ModuleAction({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.isPrimary = true,
  });
}

class ModuleMetric {
  final String label;
  final String value;

  const ModuleMetric({required this.label, required this.value});
}

class ModuleLandingPage extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<ModuleMetric> metrics;
  final List<String> highlights;
  final List<ModuleAction> actions;

  const ModuleLandingPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.metrics,
    required this.highlights,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CinematicSliverAppBar(title: title),
          SliverToBoxAdapter(
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 48,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _HeroBlock(title: title, subtitle: subtitle, icon: icon),
                    const SizedBox(height: 48),
                    _MetricsList(metrics: metrics),
                    const SizedBox(height: 48),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children:
                          highlights
                              .map(
                                (highlight) => Padding(
                                  padding: const EdgeInsets.only(bottom: 24),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Icon(
                                        CupertinoIcons.checkmark_alt,
                                        color: AppColors.libertyGreen,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Text(
                                          highlight,
                                          style: AppTheme.bodyStyle,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                    ),
                    const SizedBox(height: 48),
                    ...actions.map(
                      (action) => Padding(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: _ActionButton(action: action),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroBlock extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _HeroBlock({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.governmentBlue, size: 48),
        const SizedBox(height: 32),
        Text(
          title,
          style: AppTheme.headlineStyle,
        ),
        const SizedBox(height: 16),
        Text(
          subtitle,
          style: AppTheme.bodyStyle,
        ),
      ],
    );
  }
}

class _MetricsList extends StatelessWidget {
  final List<ModuleMetric> metrics;

  const _MetricsList({required this.metrics});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: metrics.map((metric) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                metric.value,
                style: AppTheme.subheadingStyle.copyWith(
                  color: AppColors.governmentBlue,
                  fontSize: 28,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                metric.label,
                style: AppTheme.captionStyle,
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final ModuleAction action;

  const _ActionButton({required this.action});

  @override
  Widget build(BuildContext context) {
    final background =
        action.isPrimary ? AppColors.governmentBlue : AppColors.white;
    final foreground =
        action.isPrimary ? AppColors.white : AppColors.governmentBlue;

    return CupertinoButton(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
      color: background,
      borderRadius: BorderRadius.circular(22),
      onPressed: action.onPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(action.icon, color: foreground, size: 20),
          const SizedBox(width: 12),
          Text(
            action.label,
            style: TextStyle(
              color: foreground,
              fontSize: 18,
              fontWeight: FontWeight.w500,
              fontFamily: 'Inter',
            ),
          ),
        ],
      ),
    );
  }
}

ModuleAction backAction() {
  return ModuleAction(
    label: 'Back',
    icon: CupertinoIcons.chevron_left,
    onPressed: Get.back,
    isPrimary: false,
  );
}
