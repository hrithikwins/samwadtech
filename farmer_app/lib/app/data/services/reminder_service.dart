import 'package:get/get.dart';

class ReminderService extends GetxService {
  final activeReminders = <Map<String, dynamic>>[].obs;

  Future<ReminderService> init() async {
    return this;
  }

  void scheduleTithiReminder(String name, DateTime date) {
    // Logic to calculate Tithi offset and trigger local notification
    activeReminders.add({'name': name, 'date': date});
  }
}
