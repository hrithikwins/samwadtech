import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/dharma_card.dart';

class MessageCard extends StatelessWidget {
  final String senderName;
  final String content;
  final String? time;
  final bool isLocalUser;

  const MessageCard({
    super.key,
    required this.senderName,
    required this.content,
    this.time,
    this.isLocalUser = false,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isLocalUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: 280,
        ),
        margin: const EdgeInsets.only(bottom: 12),
        child: DharmaCard(
          padding: const EdgeInsets.all(12),
          radius: 12,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                senderName.toUpperCase(),
                style: AppTheme.goldLabelStyle.copyWith(fontSize: 8),
              ),
              const SizedBox(height: 4),
              Text(content, style: AppTheme.bodyStyle.copyWith(fontSize: 15)),
              if (time != null)
                Align(
                  alignment: Alignment.bottomRight,
                  child: Text(
                    time!,
                    style: AppTheme.dataStyle.copyWith(fontSize: 8),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
