import 'package:get/get.dart';

import '../controllers/parent_organization_controller.dart';

class ParentOrganizationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ParentOrganizationController>(
      () => ParentOrganizationController(),
    );
  }
}
