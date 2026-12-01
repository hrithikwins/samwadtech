import 'package:dharma_kendra/domain/pilgrimage/entities/dharma_passport_entry.dart';

abstract class IPassportRepository {
  Future<List<DharmaPassportEntry>> getEntriesByUserId(String userId);
  Future<void> addEntry(DharmaPassportEntry entry);
}
