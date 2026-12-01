import '../../models/pilgrimage/dharma_passport.dart';
import '../../models/pilgrimage/passport_entry.dart';
import '../../models/pilgrimage/journey_summary.dart';

abstract class IPassportRepository {
  Future<DharmaPassport?> getPassport(String userId);
  Future<List<PassportEntry>> getPassportEntries(String userId);
  Future<void> addPassportEntry(PassportEntry entry);
  Future<JourneySummary?> getJourneySummary(String userId);
}
