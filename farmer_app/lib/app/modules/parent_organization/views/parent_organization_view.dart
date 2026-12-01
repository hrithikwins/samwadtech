import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import '../../../core/widgets/module_landing_page.dart';
import '../../../routes/app_pages.dart';
import '../controllers/parent_organization_controller.dart';

class ParentOrganizationView extends GetView<ParentOrganizationController> {
  const ParentOrganizationView({super.key});

  @override
  Widget build(BuildContext context) {
    return ModuleLandingPage(
      title: controller.title,
      subtitle: controller.subtitle,
      icon: CupertinoIcons.building_2_fill,
      metrics: controller.metrics,
      highlights: controller.highlights,
      actions: [
        ModuleAction(
          label: 'Manage Child Listings',
          icon: CupertinoIcons.square_list,
          onPressed: () => Get.toNamed(Routes.LISTING_PAGE),
        ),
        backAction(),
      ],
    );
  }
}
