class CharchaRoles {
  CharchaRoles._();

  static const String guest = 'guest';
  static const String member = 'member';
  static const String mod = 'mod';
  static const String admin = 'admin';

  /// Whether the user can view and enter non-verification channels
  static bool canAccessChannels(String? role) {
    if (role == null) return false;
    final r = role.trim().toLowerCase();
    return r == member || r == mod || r == admin;
  }

  /// Whether the user has moderation privileges in this community
  static bool isModOrAdmin(String? role) {
    if (role == null) return false;
    final r = role.trim().toLowerCase();
    return r == mod || r == admin;
  }

  /// Human-readable display label for role
  static String displayLabel(String? role) {
    if (role == null) return 'Guest';
    switch (role.trim().toLowerCase()) {
      case admin:
        return 'Community Admin';
      case mod:
        return 'Moderator';
      case member:
        return 'Verified Member';
      case guest:
      default:
        return 'Guest';
    }
  }
}
