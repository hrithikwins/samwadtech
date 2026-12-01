import 'package:get/get.dart';

class ActivityCenterController extends GetxController {
  final activities = <Map<String, String>>[
    {
      'title': 'Vedic Scholar Milestone',
      'description': 'Completed "Introduction to Bhagavad Gita" course.',
      'time': '2h ago',
    },
    {
      'title': 'Karma Yogi Badge',
      'description': 'Logged 10 hours of volunteer service.',
      'time': 'Yesterday',
    },
  ].obs;
}
