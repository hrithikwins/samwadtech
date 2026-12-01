import 'package:get/get.dart';

import '../../../core/widgets/module_landing_page.dart';

class ListingPageController extends GetxController {
  final title = 'Listing Workspace';
  final subtitle =
      'Manage temple, school, ashram, service, and facility listings from one operational surface.';
  final metrics = const [
    ModuleMetric(label: 'Draft listings', value: '12'),
    ModuleMetric(label: 'Pending review', value: '7'),
    ModuleMetric(label: 'Live listings', value: '134'),
  ];
  final highlights = const [
    'Create and review structured listing records before publication.',
    'Keep contact, location, verification, and service data consistent.',
    'Route approved listings into discovery and administration workflows.',
  ];
}
