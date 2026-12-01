import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/hub_service.dart';

class PeopleSidebar extends StatelessWidget {
  const PeopleSidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final service = HubService.to;

    return Obx(() {
      final participants = service.participantList;
      if (participants.isEmpty) {
        return const Center(
          child: Text('No other participants', style: TextStyle(color: Colors.grey)),
        );
      }
      return ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: participants.length,
        itemBuilder: (_, i) {
          final p = participants[i];
          final isLocal = p.sessionId == service.sessionId;
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: isLocal ? Colors.red.withOpacity(0.2) : Colors.green.withOpacity(0.2),
              child: Text(
                p.displayName.isNotEmpty ? p.displayName[0].toUpperCase() : '?',
                style: TextStyle(
                  color: isLocal ? Colors.red : Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(p.displayName, style: const TextStyle(color: Colors.white)),
            subtitle: isLocal
                ? const Text('(You)', style: TextStyle(color: Colors.grey))
                : null,
          );
        },
      );
    });
  }
}
