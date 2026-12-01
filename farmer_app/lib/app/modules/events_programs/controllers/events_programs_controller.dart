import 'package:get/get.dart';

import '../../../core/widgets/module_landing_page.dart';

class EventsProgramsController extends GetxController {
  final title = 'Events & Programs';
  final subtitle =
      'Coordinate festivals, discourses, classes, yatras, seva drives, and recurring institutional programs.';
  final metrics = const [
    ModuleMetric(label: 'Upcoming', value: '23'),
    ModuleMetric(label: 'Registrations', value: '1.9k'),
    ModuleMetric(label: 'Volunteers', value: '86'),
  ];
  final highlights = const [
    'Manage schedules, participation, capacity, and linked announcements.',
    'Support recurring programs as well as one-time festival operations.',
    'Connect event needs to volunteers, donations, and community updates.',
  ];
}
