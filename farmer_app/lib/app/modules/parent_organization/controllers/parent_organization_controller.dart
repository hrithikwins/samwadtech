import 'package:get/get.dart';

import '../../../core/widgets/module_landing_page.dart';

class ParentOrganizationController extends GetxController {
  final title = 'Parent Organization';
  final subtitle =
      'Model trusts, sampradayas, and umbrella institutions that oversee many local listings or initiatives.';
  final metrics = const [
    ModuleMetric(label: 'Child units', value: '27'),
    ModuleMetric(label: 'Governance roles', value: '11'),
    ModuleMetric(label: 'Linked programs', value: '36'),
  ];
  final highlights = const [
    'Represent organizational hierarchy without losing local autonomy.',
    'Connect schools, trusts, temples, and committees under verified ownership.',
    'Prepare governance and reporting flows for multi-branch institutions.',
  ];
}
