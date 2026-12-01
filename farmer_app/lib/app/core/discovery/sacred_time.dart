
import 'package:flutter/material.dart';
import 'package:get/get.dart';

enum DarshanStatus { open, closed, aratiSoon, festivalActive }

enum MarkerType { temple, studyCircle, festival, seva, pilgrims }

class SacredTime {
  final DateTime now;
  final List<TimeSlot> todaySchedule;
  final DarshanStatus status;
  final TimeSlot? nextEvent;
  final Duration? timeUntilNext;

  SacredTime({
    required this.now,
    this.todaySchedule = const [],
    this.status = DarshanStatus.open,
    this.nextEvent,
    this.timeUntilNext,
  });

  static SacredTime fromSchedule(List<Map<String, dynamic>> rituals) {
    final now = DateTime.now();
    final slots = rituals.map((r) {
      return TimeSlot(
        label: r['event']?.toString() ?? '',
        time: r['time']?.toString() ?? '',
        status: r['status']?.toString() ?? '',
      );
    }).toList();

    DarshanStatus status = DarshanStatus.open;
    TimeSlot? next;
    for (final slot in slots) {
      if (slot.status == 'Live') {
        status = DarshanStatus.aratiSoon;
        next = slot;
        break;
      }
    }
    if (status == DarshanStatus.open && slots.isNotEmpty) {
      next = slots.first;
    }

    return SacredTime(
      now: now,
      todaySchedule: slots,
      status: status,
      nextEvent: next,
    );
  }

  String get statusLabel {
    switch (status) {
      case DarshanStatus.open:
        return 'darshan_open'.tr;
      case DarshanStatus.closed:
        return 'darshan_closed'.tr;
      case DarshanStatus.aratiSoon:
        return 'arati_soon'.tr;
      case DarshanStatus.festivalActive:
        return 'festival_active'.tr;
    }
  }

  IconData get statusIcon {
    switch (status) {
      case DarshanStatus.open:
        return Icons.check_circle_outline;
      case DarshanStatus.closed:
        return Icons.cancel_outlined;
      case DarshanStatus.aratiSoon:
        return Icons.notifications_outlined;
      case DarshanStatus.festivalActive:
        return Icons.auto_awesome;
    }
  }

  String get timeUntilLabel {
    if (timeUntilNext == null) return '';
    final lang = (Get.locale?.languageCode ?? '').toLowerCase();
    final isHindi = lang == 'hi' || lang == 'sa';
    final minutes = timeUntilNext!.inMinutes;
    if (minutes < 60) return isHindi ? '$minutes मिनट' : '$minutes min';
    return isHindi
        ? '${timeUntilNext!.inHours} घंटे ${minutes % 60} मिनट'
        : '${timeUntilNext!.inHours}h ${minutes % 60}m';
  }
}

class TimeSlot {
  final String label;
  final String time;
  final String status;

  TimeSlot({
    required this.label,
    required this.time,
    required this.status,
  });

  bool get isLive => status == 'Live';
  bool get isUpcoming => status == 'Upcoming';
  bool get isCompleted => status == 'Completed';
}

class MarkerConfig {
  final MarkerType type;
  final DarshanStatus status;

  MarkerConfig({required this.type, this.status = DarshanStatus.open});

  IconData get icon {
    switch (type) {
      case MarkerType.temple:
        return Icons.account_balance_outlined;
      case MarkerType.studyCircle:
        return Icons.menu_book_outlined;
      case MarkerType.festival:
        return Icons.celebration_outlined;
      case MarkerType.seva:
        return Icons.handshake_outlined;
      case MarkerType.pilgrims:
        return Icons.directions_walk;
    }
  }

  IconData? get statusIndicator {
    switch (status) {
      case DarshanStatus.open:
        return null;
      case DarshanStatus.closed:
        return Icons.dark_mode_outlined;
      case DarshanStatus.aratiSoon:
        return Icons.notifications_outlined;
      case DarshanStatus.festivalActive:
        return Icons.auto_awesome;
    }
  }

  String get label {
    switch (type) {
      case MarkerType.temple:
        return 'Temple';
      case MarkerType.studyCircle:
        return 'Study Circle';
      case MarkerType.festival:
        return 'Festival';
      case MarkerType.seva:
        return 'Seva';
      case MarkerType.pilgrims:
        return 'Pilgrims';
    }
  }
}
