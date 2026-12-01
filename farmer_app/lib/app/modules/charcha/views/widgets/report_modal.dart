import 'package:flutter/material.dart';
import 'package:dharma_kendra/app/core/theme/app_colors.dart';
import 'package:dharma_kendra/app/core/theme/dharma_typography.dart';

class ReportModal extends StatefulWidget {
  final int? communityId;
  final int? channelId;
  final int? targetUserId;
  final String targetName;
  final Function(String reason, String details) onSubmit;

  const ReportModal({
    super.key,
    this.communityId,
    this.channelId,
    this.targetUserId,
    required this.targetName,
    required this.onSubmit,
  });

  static void show(
    BuildContext context, {
    int? communityId,
    int? channelId,
    int? targetUserId,
    required String targetName,
    required Function(String reason, String details) onSubmit,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ReportModal(
        communityId: communityId,
        channelId: channelId,
        targetUserId: targetUserId,
        targetName: targetName,
        onSubmit: onSubmit,
      ),
    );
  }

  @override
  State<ReportModal> createState() => _ReportModalState();
}

class _ReportModalState extends State<ReportModal> {
  String _selectedReason = 'Harassment or Hate Speech';
  final _detailsController = TextEditingController();

  final List<String> _reasons = [
    'Harassment or Hate Speech',
    'Inappropriate Voice / Audio Content',
    'Spam or Commercial Solicitation',
    'Impersonation or False Identity',
    'Other Community Violation',
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.neutral300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Report ${widget.targetName}',
              style: DharmaTypography.title(
                fontWeight: FontWeight.w700,
                color: AppColors.neutral900,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Our moderators actively review reports to ensure community safety.',
              style: DharmaTypography.caption(
                color: AppColors.neutral600,
              ),
            ),
            const SizedBox(height: 16),
            ..._reasons.map((r) => RadioListTile<String>(
                  value: r,
                  groupValue: _selectedReason,
                  title: Text(r, style: DharmaTypography.body(fontSize: 14)),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  activeColor: AppColors.governmentBlue,
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedReason = val);
                  },
                )),
            const SizedBox(height: 12),
            TextField(
              controller: _detailsController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Additional details (optional)...',
                hintStyle: DharmaTypography.body(color: AppColors.neutral400, fontSize: 13),
                filled: true,
                fillColor: AppColors.neutral100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  widget.onSubmit(_selectedReason, _detailsController.text);
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryRed,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Submit Report', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
