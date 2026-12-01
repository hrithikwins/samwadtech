import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/dharma_typography.dart';
import '../../../../data/models/consultation/consultation_models.dart';

class ConsultationHeaderWidget extends StatelessWidget {
  final ConsultationRoom room;
  final String providerName;
  final String? providerImageUrl;

  const ConsultationHeaderWidget({
    super.key,
    required this.room,
    required this.providerName,
    this.providerImageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundImage: providerImageUrl != null
                    ? NetworkImage(providerImageUrl!)
                    : null,
                backgroundColor: AppColors.templeGold.withOpacity(0.2),
                child: providerImageUrl == null
                    ? const Icon(Icons.person, color: AppColors.templeGold)
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      room.title,
                      style: DharmaTypography.h3(
                        text: room.title,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppColors.governmentBlue,
                      ),
                    ),
                    Text(
                      '$providerName • ${room.consultantType}',
                      style: DharmaTypography.caption(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              _buildStatusBadge(),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoRow(
              'Created', DateFormat('dd MMM yyyy').format(room.createdAt)),
          _buildInfoRow(
              'Privacy Mode',
              room.isAnonymous
                  ? 'Anonymous Enabled (${room.userAlias})'
                  : 'Public Profile'),
        ],
      ),
    );
  }

  Widget _buildStatusBadge() {
    final isActive = room.status == 'active';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isActive
            ? const Color(0xFF198754).withOpacity(0.1)
            : Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: isActive ? const Color(0xFF198754) : Colors.grey),
      ),
      child: Text(
        isActive ? 'Active' : 'Archived',
        style: TextStyle(
          color: isActive ? const Color(0xFF198754) : Colors.grey,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Text('$label: ',
              style: DharmaTypography.caption(
                  fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textPrimary)),
          Text(value, style: DharmaTypography.caption(fontSize: 12, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
