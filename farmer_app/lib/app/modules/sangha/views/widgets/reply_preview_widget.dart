import 'package:flutter/material.dart';
import '../../../../core/theme/dharma_typography.dart';
import '../../../../core/theme/app_colors.dart';

class ReplyPreviewBar extends StatelessWidget {
  final String senderName;
  final String content;
  final VoidCallback onCancel;

  const ReplyPreviewBar({
    super.key,
    required this.senderName,
    required this.content,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      decoration: BoxDecoration(
        color: AppColors.blueLight.withOpacity(0.5),
        border: Border(
          top: BorderSide(color: AppColors.border.withOpacity(0.5)),
          left: const BorderSide(color: AppColors.governmentBlue, width: 3),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  senderName,
                  style: DharmaTypography.caption(
                    color: AppColors.governmentBlue,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  content,
                  style: DharmaTypography.bodyStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onCancel,
            child: Icon(
              Icons.close,
              color: AppColors.textTertiary,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}
