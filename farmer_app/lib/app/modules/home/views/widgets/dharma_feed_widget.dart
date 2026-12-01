import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class DharmaFeedWidget extends StatelessWidget {
  final List<dynamic> feedItems;

  const DharmaFeedWidget({super.key, required this.feedItems});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            'Sangha Feed',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        if (feedItems.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('No updates available at the moment.'),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: feedItems.length,
            itemBuilder: (context, index) {
              final item = feedItems[index];
              final title = item is Map ? (item['title']?.toString() ?? 'Update') : 'Update';
              final subtitle = item is Map ? (item['subtitle']?.toString() ?? '') : '';
              return ListTile(
                leading: Icon(
                  _iconForType(item is Map ? (item['feed_type']?.toString() ?? '') : ''),
                  color: AppColors.governmentBlue,
                ),
                title: Text(title),
                subtitle: subtitle.isNotEmpty ? Text(subtitle) : null,
              );
            },
          ),
      ],
    );
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'event': return Icons.event;
      case 'volunteer': return Icons.volunteer_activism;
      default: return Icons.notifications;
    }
  }
}
