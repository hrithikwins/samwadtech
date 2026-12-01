import 'package:get/get.dart';

import '../controllers/org_governance_controller.dart';

class OrgGovernanceBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OrgGovernanceController>(() => OrgGovernanceController());
  }
}
