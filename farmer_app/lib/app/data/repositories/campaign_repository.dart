import 'package:flutter/foundation.dart';
import '../models/donations/campaign.dart';
import '../services/database_service.dart';
import 'interfaces/i_campaign_repository.dart';

class CampaignRepository implements ICampaignRepository {
  final DatabaseService _db = DatabaseService.to;

  Future<void> ensureTables() async {}

  @override
  Future<List<DonationCampaign>> getActiveCampaigns() async {
    await ensureTables();
    try {
      final result = await _db.crudGet(
        'campaigns',
        queryParams: {
          'status': 'active',
          'order_by': 'created_at',
          'order': 'desc',
        },
      );
      return result.map((r) {
        final col = r.toColumnMap();
        return DonationCampaign(
          id: col['id']?.toString() ?? '',
          organizationId: col['organization_id']?.toString() ?? '',
          title: col['title']?.toString() ?? '',
          description: col['description']?.toString() ?? '',
          targetAmount: (col['target_amount'] as num?)?.toDouble() ?? 0,
          currentAmount: (col['current_amount'] as num?)?.toDouble() ?? 0,
          startDate: col['start_date'] is DateTime ? col['start_date'] as DateTime : DateTime.now(),
          endDate: col['end_date'] is DateTime ? col['end_date'] as DateTime : null,
          status: col['status']?.toString() ?? 'active',
          imageUrl: col['image_url']?.toString(),
        );
      }).toList();
    } catch (e) {
      debugPrint('Campaign query error: $e');
      return [];
    }
  }

  @override
  Future<DonationCampaign> getCampaignById(String id) async {
    try {
      final result = await _db.crudGet(
        'campaigns',
        queryParams: {'id': id},
      );
      if (result.isEmpty) throw Exception('Campaign not found');
      final col = result.first.toColumnMap();
      return DonationCampaign(
        id: col['id']?.toString() ?? '',
        organizationId: col['organization_id']?.toString() ?? '',
        title: col['title']?.toString() ?? '',
        description: col['description']?.toString() ?? '',
        targetAmount: (col['target_amount'] as num?)?.toDouble() ?? 0,
        currentAmount: (col['current_amount'] as num?)?.toDouble() ?? 0,
        startDate: col['start_date'] is DateTime ? col['start_date'] as DateTime : DateTime.now(),
        endDate: col['end_date'] is DateTime ? col['end_date'] as DateTime : null,
        status: col['status']?.toString() ?? 'active',
        imageUrl: col['image_url']?.toString(),
      );
    } catch (e) {
      debugPrint('Campaign by id error: $e');
      rethrow;
    }
  }

  @override
  Future<List<DonationCampaign>> getCampaignsByOrganization(String organizationId) async {
    try {
      final result = await _db.crudGet(
        'campaigns',
        queryParams: {
          'organization_id': organizationId,
          'order_by': 'created_at',
          'order': 'desc',
        },
      );
      return result.map((r) {
        final col = r.toColumnMap();
        return DonationCampaign(
          id: col['id']?.toString() ?? '',
          organizationId: col['organization_id']?.toString() ?? '',
          title: col['title']?.toString() ?? '',
          description: col['description']?.toString() ?? '',
          targetAmount: (col['target_amount'] as num?)?.toDouble() ?? 0,
          currentAmount: (col['current_amount'] as num?)?.toDouble() ?? 0,
          startDate: col['start_date'] is DateTime ? col['start_date'] as DateTime : DateTime.now(),
          endDate: col['end_date'] is DateTime ? col['end_date'] as DateTime : null,
          status: col['status']?.toString() ?? 'active',
          imageUrl: col['image_url']?.toString(),
        );
      }).toList();
    } catch (e) {
      debugPrint('Campaigns by org error: $e');
      return [];
    }
  }

  @override
  Future<List<CampaignMilestone>> getMilestones(String campaignId) async {
    try {
      final result = await _db.crudGet(
        'campaign_milestones',
        queryParams: {'campaign_id': campaignId},
      );
      return result.map((r) {
        final col = r.toColumnMap();
        return CampaignMilestone(
          id: col['id']?.toString() ?? '',
          campaignId: col['campaign_id']?.toString() ?? '',
          title: col['title']?.toString() ?? '',
          description: col['description']?.toString() ?? '',
          amountThreshold: (col['amount_threshold'] as num?)?.toDouble() ?? 0,
          isReached: col['is_reached'] == true,
          reachedAt: col['reached_at'] is DateTime ? col['reached_at'] as DateTime : null,
        );
      }).toList();
    } catch (e) {
      debugPrint('Milestones error: $e');
      return [];
    }
  }

  @override
  Future<CampaignProgress> getProgress(String campaignId) async {
    try {
      final result = await _db.crudGet(
        'campaign_progress',
        queryParams: {'campaign_id': campaignId, 'limit': '1'},
      );
      if (result.isNotEmpty) {
        final col = result.first.toColumnMap();
        return CampaignProgress(
          campaignId: campaignId,
          percentage: (col['percentage'] as num?)?.toDouble() ?? 0,
          donorCount: col['donor_count'] as int? ?? 0,
          lastUpdatedAt: col['updated_at'] is DateTime ? col['updated_at'] as DateTime : DateTime.now(),
        );
      }
    } catch (e) {
      debugPrint('Progress error: $e');
    }
    final campaign = await getCampaignById(campaignId);
    final percentage = campaign.targetAmount == 0 ? 0.0 : (campaign.currentAmount / campaign.targetAmount) * 100;
    return CampaignProgress(
      campaignId: campaignId,
      percentage: percentage.clamp(0, 100),
      donorCount: 0,
      lastUpdatedAt: DateTime.now(),
    );
  }

  @override
  Future<void> saveCampaign(DonationCampaign campaign) async {
    try {
      final existing = await _db.crudGet('campaigns', queryParams: {'id': campaign.id});
      if (existing.isNotEmpty) {
        await _db.crudUpdate('campaigns', campaign.id, {
          'current_amount': campaign.currentAmount,
          'status': campaign.status,
          'title': campaign.title,
          'description': campaign.description,
          'target_amount': campaign.targetAmount,
          'image_url': campaign.imageUrl,
        });
      } else {
        await _db.crudCreate('campaigns', {
          'id': campaign.id,
          'organization_id': campaign.organizationId,
          'title': campaign.title,
          'description': campaign.description,
          'target_amount': campaign.targetAmount,
          'current_amount': campaign.currentAmount,
          'start_date': campaign.startDate.toIso8601String(),
          'end_date': campaign.endDate?.toIso8601String(),
          'status': campaign.status,
          'image_url': campaign.imageUrl,
        });
      }
    } catch (e) {
      debugPrint('Campaign save error: $e');
    }
  }
}
