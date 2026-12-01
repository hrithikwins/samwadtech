import '../theme/dharma_typography.dart';

/// Central role definitions for Dharma Kendra.
/// Consultants = specialist roles offering dakshina-based services.
/// Buddies = all other user roles (seekers, pilgrims, volunteers, students, explorers).
abstract class DharmaRoles {
  /// Roles that appear in the Consult tab and ConsultationRoomView.
  static const Set<String> consultant = {
    'PANDIT',
    'ASTROLOGER',
    'YOGA_INSTRUCTOR',
    'AYURVEDA_ACHARYA',
    'ACHARYA',
    'PUJARI',
    'PRIEST',
    'TEACHER',
  };

  /// Roles that appear in the Buddies tab. Computed as complement of consultant.
  static const Set<String> buddy = {
    'SEEKER',
    'PILGRIM',
    'STUDENT',
    'VOLUNTEER',
  };

  /// Explorer category value in the DB (not a role field value).
  static const String explorerCategory = 'explorer';

  /// Returns whether a DB role string belongs to the Consult tab.
  static bool isConsultant(String? role) {
    if (role == null || role.isEmpty) return false;
    return consultant.contains(role.trim().toUpperCase());
  }

  /// Returns whether a DB role string belongs to the Buddies tab.
  static bool isBuddy(String? role, {String? category}) {
    if (category?.toLowerCase() == explorerCategory) return true;
    return !isConsultant(role);
  }

  /// Human-readable display label for a role.
  static String displayLabel(String? role, {String? category}) {
    if (category?.toLowerCase() == explorerCategory) return 'Explorer';
    switch (role?.trim().toUpperCase()) {
      case 'SEEKER':
        return 'Seeker';
      case 'PILGRIM':
        return 'Pilgrim';
      case 'STUDENT':
        return 'Student / Shishya';
      case 'VOLUNTEER':
        return 'Sewa Volunteer';
      case 'PANDIT':
        return 'Pandit / Acharya';
      case 'ASTROLOGER':
        return 'Astrologer';
      case 'YOGA_INSTRUCTOR':
        return 'Yoga Instructor';
      case 'AYURVEDA_ACHARYA':
        return 'Ayurveda Acharya';
      case 'ACHARYA':
        return 'Acharya';
      case 'PUJARI':
        return 'Pujari';
      case 'PRIEST':
        return 'Priest';
      case 'TEACHER':
        return 'Teacher';
      default:
        return role != null && role.isNotEmpty ? role.toTitleCase() : 'Seeker';
    }
  }

  /// Passport badge title for role.
  static String passportBadge(String? role, {String? category}) {
    if (category?.toLowerCase() == explorerCategory) return 'Dharma Explorer';
    switch (role?.trim().toUpperCase()) {
      case 'SEEKER':
        return 'Novice Seeker';
      case 'PILGRIM':
        return 'Dharma Pilgrim';
      case 'STUDENT':
        return 'Shishya';
      case 'VOLUNTEER':
        return 'Seva Warrior';
      case 'PANDIT':
        return 'Dharma Acharya';
      default:
        return 'Dharma Seeker';
    }
  }

  /// Roles available for switching in ProfileView (all real DB roles).
  static const List<({String role, String label})> switchableRoles = [
    (role: 'SEEKER', label: 'Seeker'),
    (role: 'PILGRIM', label: 'Pilgrim'),
    (role: 'STUDENT', label: 'Student'),
    (role: 'VOLUNTEER', label: 'Volunteer'),
    (role: 'PANDIT', label: 'Pandit'),
  ];

  /// Maps Dharma Kendra mobile DB role string -> MayaJagat 3D 10-role enum ID.
  static String toGameRole(String? role) {
    final norm = role?.trim().toUpperCase() ?? '';
    switch (norm) {
      case 'PANDIT':
      case 'PUJARI':
      case 'PRIEST':
      case 'ACHARYA':
        return 'PANDIT';
      case 'VOLUNTEER':
      case 'SEVA_VOLUNTEER':
        return 'SEVA_VOLUNTEER';
      case 'ASTROLOGER':
        return 'ASTROLOGER';
      case 'STUDENT':
      case 'TEACHER':
      case 'YOGA_INSTRUCTOR':
      case 'AYURVEDA_ACHARYA':
      case 'LOCAL_GUIDE':
        return 'LOCAL_GUIDE';
      case 'TILAK_SEVAK':
      case 'SWEETS_SELLER':
      case 'E_RICKSHAW_DRIVER':
      case 'GUESTHOUSE_MANAGER':
      case 'TOURIST':
      case 'DEVOTEE':
        return norm;
      case 'SEEKER':
      case 'PILGRIM':
      default:
        return 'DEVOTEE';
    }
  }

  /// Maps MayaJagat 3D role ID -> canonical Dharma Kendra mobile DB role string.
  static String fromGameRole(String? gameRole) {
    final norm = gameRole?.trim().toUpperCase() ?? '';
    switch (norm) {
      case 'PANDIT':
        return 'PANDIT';
      case 'SEVA_VOLUNTEER':
        return 'VOLUNTEER';
      case 'ASTROLOGER':
        return 'ASTROLOGER';
      case 'LOCAL_GUIDE':
        return 'TEACHER';
      case 'TOURIST':
        return 'SEEKER';
      case 'DEVOTEE':
        return 'PILGRIM';
      default:
        return norm.isNotEmpty ? norm : 'SEEKER';
    }
  }
}
