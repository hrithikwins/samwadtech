import 'package:dharma_kendra/domain/pilgrimage/value_objects/pilgrimage_enums.dart';

class DharmaPassportEntry {
  final String entryId;
  final String userId;
  final PassportEntryType entryType;
  final String referenceId;
  final DateTime timestamp;
  final String title;
  final String? description;
  final Map<String, dynamic> metadata;

  DharmaPassportEntry({
    required this.entryId,
    required this.userId,
    required this.entryType,
    required this.referenceId,
    required this.timestamp,
    required this.title,
    this.description,
    this.metadata = const {},
  });
}
