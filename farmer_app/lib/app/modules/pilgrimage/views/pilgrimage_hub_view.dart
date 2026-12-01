import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dharma_kendra/app/core/theme/app_colors.dart';
import 'package:dharma_kendra/app/core/theme/app_theme.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_card.dart';
import 'package:dharma_kendra/app/modules/pilgrimage/controllers/pilgrimage_controller.dart';
import 'package:dharma_kendra/domain/pilgrimage/entities/pilgrimage_journey.dart';
import 'package:dharma_kendra/domain/pilgrimage/entities/pilgrimage_route.dart';
import 'package:dharma_kendra/domain/pilgrimage/entities/temple_visit.dart';
import 'package:dharma_kendra/app/modules/pilgrimage/views/route_explorer_view.dart';

class PilgrimageHubView extends GetView<PilgrimageController> {
  const PilgrimageHubView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilgrimage Hub'),
        backgroundColor: AppColors.governmentBlue,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = controller.hubData.value;
        if (data == null) {
          return const Center(child: Text('No data available'));
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('My Journeys'),
              ...data.myJourneys.map((j) => _buildJourneyCard(j)),
              const SizedBox(height: 24),
              _buildSectionTitle('Sacred Routes'),
              SizedBox(
                height: 120,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: data.sacredRoutes.map((r) => _buildRouteCard(r)).toList(),
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('Recent Temple Visits'),
              ...data.recentVisits.map((v) => _buildVisitTile(v)),
              const SizedBox(height: 24),
              _buildSectionTitle('Certificates'),
              if (data.certificates.isEmpty)
                const Text('No certificates earned yet.')
              else
                ...data.certificates.map((c) => ListTile(title: Text('Certificate for ${c.routeId}'))),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title.toUpperCase(),
        style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 1.5),
      ),
    );
  }

  Widget _buildJourneyCard(PilgrimageJourney journey) {
    return DharmaCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text('Journey on ${journey.routeId}'),
        subtitle: Text('Status: ${journey.status.name}'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          controller.loadRouteDetails(journey.routeId);
          Get.to(() => const RouteExplorerView());
        },
      ),
    );
  }

  Widget _buildRouteCard(PilgrimageRoute route) {
    return Container(
      width: 200,
      margin: const EdgeInsets.only(right: 12),
      child: DharmaCard(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(route.name, style: AppTheme.labelStyle, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () {
                  controller.loadRouteDetails(route.routeId);
                  Get.to(() => const RouteExplorerView());
                },
                child: const Text('Explore'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVisitTile(TempleVisit visit) {
    return ListTile(
      leading: const Icon(Icons.temple_hindu, color: AppColors.templeGold),
      title: Text(visit.templeUid),
      subtitle: Text(visit.timestamp.toString()),
      trailing: Text(visit.verificationStatus.name),
    );
  }
}
