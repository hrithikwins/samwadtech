import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/dharma_app_bar.dart';
import '../../../core/widgets/dharma_button.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../data/models/provider_aggregate.dart';
import '../../../core/widgets/verification_badge.dart';
import '../controllers/provider_profile_controller.dart';

class ProviderProfileView extends GetView<ProviderProfileController> {
  const ProviderProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DharmaAppBar(
        title: 'Dharma Resume',
        actions: [
          Obx(() => IconButton(
                onPressed: controller.toggleFollow,
                icon: Icon(
                  controller.isFollowing.value
                      ? Icons.favorite
                      : Icons.favorite_border,
                  color: controller.isFollowing.value
                      ? Colors.red
                      : AppColors.heritageBrown,
                ),
              )),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CupertinoActivityIndicator());
        }

        final p = controller.provider.value;
        if (p == null) {
          return const Center(child: Text('Provider not found'));
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(p),
              const SizedBox(height: 32),
              _buildActions(),
              const SizedBox(height: 40),
              _buildIdentityBadges(p),
              const SizedBox(height: 32),
              _buildSection('Lineage & Tradition', _buildLineage(p)),
              const SizedBox(height: 32),
              _buildSection('Professional Timeline', _buildTimeline(p)),
              const SizedBox(height: 32),
              _buildSection('Teaching & Impact', _buildTeachingImpact(p)),
              const SizedBox(height: 32),
              _buildSection('Service Record', _buildServiceRecord(p)),
              const SizedBox(height: 32),
              _buildSection('Trust & Affiliations', _buildTrustProfile(p)),
              const SizedBox(height: 32),
              _buildUpcomingEvents(p),
              const SizedBox(height: 48),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildHeader(ProviderAggregate p) {
    return Row(
      children: [
        Hero(
          tag: 'provider_${p.userId}',
          child: Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              image: DecorationImage(
                image: NetworkImage(p.imageUrl),
                fit: BoxFit.cover,
              ),
              border: Border.all(color: AppColors.templeGold, width: 2),
            ),
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                p.name,
                style: AppTheme.headlineStyle.copyWith(fontSize: 24),
              ),
              const SizedBox(height: 4),
              Text(
                p.location,
                style: AppTheme.labelStyle.copyWith(color: AppColors.heritageBrownLight),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: p.trust.verifications.map<Widget>((v) => VerificationBadge(type: v.status)).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildIdentityBadges(ProviderAggregate p) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: p.identity.roles.map<Widget>((role) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.governmentBlue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              role,
              style: AppTheme.labelStyle.copyWith(
                color: AppColors.governmentBlue,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          )).toList(),
    );
  }

  Widget _buildSection(String title, Widget content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title.toUpperCase(), style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 1.5)),
        const SizedBox(height: 16),
        content,
      ],
    );
  }

  Widget _buildLineage(ProviderAggregate p) {
    return DharmaCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildLineageItem(Icons.auto_stories, 'Tradition', p.lineage.tradition),
          _buildLineageItem(Icons.history_edu, 'Sampradaya', p.lineage.sampradaya),
          _buildLineageItem(Icons.person_outline, 'Guru', p.lineage.guru),
          _buildLineageItem(Icons.account_balance, 'Institution', p.lineage.institution),
        ],
      ),
    );
  }

  Widget _buildLineageItem(IconData icon, String label, String? value) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.templeGold),
          const SizedBox(width: 12),
          Text('$label: ', style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.bold)),
          Text(value, style: AppTheme.bodyStyle.copyWith(fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildTimeline(ProviderAggregate p) {
    if (p.timeline.isEmpty) {
      return _buildEmptyState('No timeline events yet', 'Add Event');
    }
    return Column(
      children: p.timeline.map<Widget>((event) => Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: const BoxDecoration(color: AppColors.templeGold, shape: BoxShape.circle),
                    ),
                    Container(width: 2, height: 40, color: AppColors.warmWhite),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(DateFormat('MMM yyyy').format(event.date), style: AppTheme.labelStyle.copyWith(fontSize: 10)),
                      Text(event.title, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold)),
                      if (event.description != null)
                        Text(event.description!, style: AppTheme.labelStyle.copyWith(fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          )).toList(),
    );
  }

  Widget _buildTeachingImpact(ProviderAggregate p) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildImpactStat('Students', p.teaching.totalStudents.toString()),
        _buildImpactStat('Workshops', p.teaching.workshopsConducted.toString()),
        _buildImpactStat('Circles', p.teaching.studyCirclesLed.toString()),
      ],
    );
  }

  Widget _buildImpactStat(String label, String value) {
    return Column(
      children: [
        Text(value, style: AppTheme.headlineStyle.copyWith(fontSize: 20, color: AppColors.governmentBlue)),
        Text(label, style: AppTheme.labelStyle.copyWith(fontSize: 10)),
      ],
    );
  }

  Widget _buildServiceRecord(ProviderAggregate p) {
    return DharmaCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildServiceItem('Consultations', p.service.consultationsCompleted),
          _buildServiceItem('Events Hosted', p.service.eventsHosted),
          _buildServiceItem('Volunteer Hours', p.service.volunteerHours),
        ],
      ),
    );
  }

  Widget _buildServiceItem(String label, int count) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTheme.bodyStyle.copyWith(fontSize: 14)),
          Text(count.toString(), style: AppTheme.dataStyle.copyWith(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildTrustProfile(ProviderAggregate p) {
    return Column(
      children: [
        ...p.trust.affiliations.map<Widget>((aff) => DharmaCard(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.account_balance, color: AppColors.heritageBrown),
                title: Text('Affiliated Organization', style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.bold)),
                subtitle: Text(aff.relationshipType, style: AppTheme.labelStyle.copyWith(fontSize: 12)),
                trailing: aff.isVerifiedByOrganization ? const Icon(Icons.verified, color: AppColors.libertyGreen, size: 16) : null,
              ),
            )),
        if (p.trust.certificates.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Wrap(
              spacing: 8,
              children: p.trust.certificates.map<Widget>((cert) => Chip(
                    label: Text(cert, style: const TextStyle(fontSize: 10)),
                    backgroundColor: AppColors.warmWhite,
                  )).toList(),
            ),
          ),
      ],
    );
  }

  Widget _buildUpcomingEvents(ProviderAggregate p) {
    if (p.upcomingEvents.isEmpty) {
      return _buildSection('Upcoming Appearances', _buildEmptyState('No upcoming events', 'Notify Me'));
    }
    return _buildSection('Upcoming Appearances', const Text('Event List Placeholder'));
  }

  Widget _buildEmptyState(String message, String cta) {
    return Center(
      child: Column(
        children: [
          Text(message, style: AppTheme.labelStyle.copyWith(fontStyle: FontStyle.italic)),
          const SizedBox(height: 8),
          CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: () {},
            child: Text(cta, style: AppTheme.goldLabelStyle.copyWith(fontSize: 12, decoration: TextDecoration.underline)),
          ),
        ],
      ),
    );
  }

  Widget _buildActions() {
    return Row(
      children: [
        Expanded(
          child: DharmaButton(
            label: 'Request Consultation',
            onPressed: controller.requestConsultation,
          ),
        ),
      ],
    );
  }
}
