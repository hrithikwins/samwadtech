class DharmaProfile {
  final String userId;
  final String primaryEmail;
  final List<String> activePersonas;
  final DateTime createdAt;

  DharmaProfile({
    required this.userId,
    required this.primaryEmail,
    required this.activePersonas,
    required this.createdAt,
  });
}
