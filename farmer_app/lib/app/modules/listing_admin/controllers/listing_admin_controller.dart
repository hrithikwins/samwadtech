import 'package:get/get.dart';

import '../../../core/widgets/module_landing_page.dart';

class ListingAdminController extends GetxController {
  final title = 'Listing Admin';
  final subtitle =
      'Review submissions, verify records, and keep public listing quality high before they reach devotees.';
  final metrics = const [
    ModuleMetric(label: 'Review queue', value: '18'),
    ModuleMetric(label: 'Flagged edits', value: '5'),
    ModuleMetric(label: 'SLA health', value: '96%'),
  ];
  final highlights = const [
    'Approve, reject, or request corrections for institution submissions.',
    'Surface duplicate, incomplete, and low-confidence records for review.',
    'Maintain audit trails for listing changes and administrative actions.',
  ];
}
