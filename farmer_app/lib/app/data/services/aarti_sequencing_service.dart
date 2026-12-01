import 'package:get/get.dart';

class AartiSequencingService extends GetxService {
  Future<AartiSequencingService> init() async {
    return this;
  }

  /// Calculates the next available aarti across multiple deities.
  /// Standard pattern: Principal Deity -> Secondary Deities -> Universal Aarti.
  List<Map<String, dynamic>> sequenceAartis(List<Map<String, dynamic>> rawRituals) {
    if (rawRituals.isEmpty) return [];

    // Sort rituals by time
    final sorted = List<Map<String, dynamic>>.from(rawRituals);
    sorted.sort((a, b) => a['time'].toString().compareTo(b['time'].toString()));

    // Tag the principal sequence
    for (int i = 0; i < sorted.length; i++) {
      if (i == 0) {
        sorted[i]['type'] = 'PRINCIPAL';
      } else {
        sorted[i]['type'] = 'ANCILLARY';
      }
    }

    return sorted;
  }
}
