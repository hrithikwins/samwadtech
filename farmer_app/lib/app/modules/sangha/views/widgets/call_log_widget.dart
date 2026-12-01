import 'package:flutter/material.dart';
import '../../../../core/theme/dharma_typography.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../communication/models/communication_models.dart';

class CallLogTile extends StatelessWidget {
  final CallLog callLog;
  final VoidCallback? onCallBack;
  final VoidCallback? onVideoCall;

  const CallLogTile({
    super.key,
    required this.callLog,
    this.onCallBack,
    this.onVideoCall,
  });

  @override
  Widget build(BuildContext context) {
    final isMissed = callLog.type == CallType.missed;

    IconData callIcon;
    Color iconColor;
    String label;

    switch (callLog.type) {
      case CallType.incoming:
        callIcon = Icons.call_received;
        iconColor = AppColors.success;
        label = 'Incoming';
      case CallType.outgoing:
        callIcon = Icons.call_made;
        iconColor = AppColors.governmentBlue;
        label = 'Outgoing';
      case CallType.missed:
        callIcon = Icons.call_missed;
        iconColor = AppColors.error;
        label = 'Missed';
    }

    final timeStr = DateFormat('h:mm a').format(callLog.timestamp.toLocal());
    final durationStr = callLog.durationSeconds > 0
        ? '${callLog.durationSeconds ~/ 60}:${(callLog.durationSeconds % 60).toString().padLeft(2, '0')} min'
        : null;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isMissed
                  ? AppColors.error.withOpacity(0.1)
                  : AppColors.governmentBlue.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(callIcon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      callLog.callerName,
                      style: DharmaTypography.bodyStyle(
                        fontSize: 14,
                        fontWeight: isMissed ? FontWeight.w600 : FontWeight.w500,
                        color: isMissed ? AppColors.error : AppColors.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      timeStr,
                      style: DharmaTypography.caption(
                        fontSize: 11,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      label,
                      style: DharmaTypography.caption(
                        fontSize: 12,
                        color: iconColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (durationStr != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        '· $durationStr',
                        style: DharmaTypography.caption(
                          fontSize: 11,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if (!isMissed) ...[
            const SizedBox(width: 4),
            IconButton(
              icon: const Icon(Icons.call, color: AppColors.governmentBlue, size: 20),
              onPressed: onCallBack,
              splashRadius: 20,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            ),
            IconButton(
              icon: const Icon(Icons.videocam, color: AppColors.governmentBlue, size: 20),
              onPressed: onVideoCall,
              splashRadius: 20,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            ),
          ],
        ],
      ),
    );
  }
}

class CallLogSection extends StatelessWidget {
  final List<CallLog> callLogs;
  final bool showHeader;
  final VoidCallback? onCallBack;
  final VoidCallback? onVideoCall;

  const CallLogSection({
    super.key,
    required this.callLogs,
    this.showHeader = true,
    this.onCallBack,
    this.onVideoCall,
  });

  @override
  Widget build(BuildContext context) {
    if (callLogs.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showHeader)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                Icon(Icons.history, size: 16, color: AppColors.textTertiary),
                const SizedBox(width: 6),
                Text(
                  'Call Logs',
                  style: DharmaTypography.caption(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
        ...callLogs.map((log) => CallLogTile(
          callLog: log,
          onCallBack: onCallBack,
          onVideoCall: onVideoCall,
        )),
        const SizedBox(height: 8),
      ],
    );
  }
}
