import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show CircleAvatar, Icons;
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cinematic_app_bar.dart';
import '../../../core/widgets/fade_in_entrance.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../core/widgets/dharma_empty_state.dart';
import '../../../core/widgets/skeleton_widgets.dart';
import '../../../data/services/database_service.dart';

class ServiceLinktreeView extends StatelessWidget {
  final String providerId;
  final String providerName;

  const ServiceLinktreeView({
    super.key,
    required this.providerId,
    required this.providerName,
  });

  @override
  Widget build(BuildContext context) {
    final db = DatabaseService.to;

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CinematicSliverAppBar(title: providerName),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                children: [
                  FadeInEntrance(
                    child: CircleAvatar(
                      radius: 50,
                      backgroundColor: AppColors.governmentBlue.withOpacity(0.08),
                      child: Text(
                        providerName.isNotEmpty ? providerName[0].toUpperCase() : 'P',
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: AppColors.governmentBlue,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'PANDIT & SCHOLAR',
                    style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2),
                  ),
                  const SizedBox(height: 40),
                  FutureBuilder<Result>(
                    future: db.crudGet('provider_hub_links', queryParams: {'provider_id': providerId}),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Column(
                          children: [
                            SkeletonListTile(),
                            SizedBox(height: 12),
                            SkeletonListTile(),
                          ],
                        );
                      }
                      final List<dynamic> links =
                          snapshot.hasData && snapshot.data!.isNotEmpty
                              ? snapshot.data!.toList()
                              : const [];

                      if (links.isEmpty) {
                        return const DharmaEmptyState(
                          icon: Icons.link_off_rounded,
                          title: 'No Services Listed',
                          description: 'This scholar currently has no public services listed.',
                        );
                      }

                      return Column(
                        children:
                            links.asMap().entries.map((entry) {
                              final index = entry.key;
                              final link = entry.value;
                              final title = (link is DbRow ? (link['link_title'] ?? link[0]) : link[0]).toString();
                              final type = (link is DbRow ? (link['link_type'] ?? link[2]) : link[2]).toString();
                              return FadeInEntrance(
                                delay: Duration(milliseconds: 100 * index),
                                child: _buildLinkCard(
                                  title,
                                  type,
                                ),
                              );
                            }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLinkCard(String title, String type) {
    IconData icon;
    switch (type) {
      case 'BOOKING':
        icon = CupertinoIcons.calendar;
        break;
      case 'DOC':
        icon = CupertinoIcons.doc_text;
        break;
      default:
        icon = CupertinoIcons.link;
    }

    return DharmaCard(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      onTap: () => Get.snackbar('Link', 'Opening $title...'),
      child: Row(
        children: [
          Icon(icon, color: AppColors.governmentBlue, size: 20),
          const SizedBox(width: 16),
          Text(
            title,
            style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          const Icon(
            CupertinoIcons.chevron_right,
            size: 14,
            color: AppColors.heritageBrownLight,
          ),
        ],
      ),
    );
  }
}
