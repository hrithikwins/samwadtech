import 'package:flutter/material.dart';
import 'entity_type.dart';

class EntityHubConfig {
  final EntityType type;
  final String title;
  final IconData icon;
  final Color accentColor;
  final List<HubSection> sections;

  const EntityHubConfig({
    required this.type,
    required this.title,
    required this.icon,
    required this.accentColor,
    required this.sections,
  });

  static const Map<EntityType, EntityHubConfig> defaults = {
    EntityType.temple: EntityHubConfig(
      type: EntityType.temple,
      title: 'Temple',
      icon: Icons.temple_hindu,
      accentColor: Color(0xFFD4A44A),
      sections: HubSection.defaultTempleSections,
    ),
    EntityType.ashram: EntityHubConfig(
      type: EntityType.ashram,
      title: 'Ashram',
      icon: Icons.nature_people,
      accentColor: Color(0xFF6B8E23),
      sections: HubSection.defaultAshramSections,
    ),
    EntityType.gurukul: EntityHubConfig(
      type: EntityType.gurukul,
      title: 'Gurukul',
      icon: Icons.school,
      accentColor: Color(0xFF4A6FA5),
      sections: HubSection.defaultGurukulSections,
    ),
    EntityType.event: EntityHubConfig(
      type: EntityType.event,
      title: 'Event',
      icon: Icons.event,
      accentColor: Color(0xFFC25A3C),
      sections: HubSection.defaultEventSections,
    ),
    EntityType.studyCircle: EntityHubConfig(
      type: EntityType.studyCircle,
      title: 'Study Circle',
      icon: Icons.menu_book,
      accentColor: Color(0xFF8B4513),
      sections: HubSection.defaultStudyCircleSections,
    ),
    EntityType.teacher: EntityHubConfig(
      type: EntityType.teacher,
      title: 'Teacher',
      icon: Icons.person,
      accentColor: Color(0xFF5B3A29),
      sections: HubSection.defaultTeacherSections,
    ),
  };
}

class HubSection {
  final String id;
  final String label;
  final IconData icon;

  const HubSection({
    required this.id,
    required this.label,
    required this.icon,
  });

  static const about = HubSection(id: 'about', label: 'About', icon: Icons.info_outline);
  static const schedule = HubSection(id: 'schedule', label: 'Schedule', icon: Icons.schedule);
  static const events = HubSection(id: 'events', label: 'Events', icon: Icons.event);
  static const teachers = HubSection(id: 'teachers', label: 'Teachers', icon: Icons.person);
  static const community = HubSection(id: 'community', label: 'Community', icon: Icons.group);
  static const programs = HubSection(id: 'programs', label: 'Programs', icon: Icons.school);
  static const seva = HubSection(id: 'seva', label: 'Seva', icon: Icons.volunteer_activism);
  static const media = HubSection(id: 'media', label: 'Media', icon: Icons.photo_library);
  static const discussion = HubSection(id: 'discussion', label: 'Discussion', icon: Icons.chat);
  static const members = HubSection(id: 'members', label: 'Members', icon: Icons.people);
  static const curriculum = HubSection(id: 'curriculum', label: 'Curriculum', icon: Icons.library_books);

  static const defaultTempleSections = [about, schedule, events, teachers, seva, media, discussion];
  static const defaultAshramSections = [about, schedule, programs, seva, community, discussion];
  static const defaultGurukulSections = [about, curriculum, teachers, programs, members, discussion];
  static const defaultEventSections = [about, schedule, teachers, community, discussion];
  static const defaultStudyCircleSections = [about, schedule, curriculum, members, discussion];
  static const defaultTeacherSections = [about, programs, community, media];
}
