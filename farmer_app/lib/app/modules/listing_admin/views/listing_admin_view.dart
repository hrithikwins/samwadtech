import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import '../../../core/widgets/module_landing_page.dart';
import '../../../routes/app_pages.dart';
import '../controllers/listing_admin_controller.dart';

class ListingAdminView extends GetView<ListingAdminController> {
  const ListingAdminView({super.key});

  @override
  Widget build(BuildContext context) {
    return ModuleLandingPage(
      title: controller.title,
      subtitle: controller.subtitle,
      icon: CupertinoIcons.checkmark_shield,
      metrics: controller.metrics,
      highlights: controller.highlights,
      actions: [
        ModuleAction(
          label: 'Open Governance',
          icon: CupertinoIcons.building_2_fill,
          onPressed: () => Get.toNamed(Routes.ORG_GOVERNANCE),
        ),
        backAction(),
      ],
    );
  }
}
