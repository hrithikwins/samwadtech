import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import '../../../core/widgets/module_landing_page.dart';
import '../../../routes/app_pages.dart';
import '../controllers/listing_page_controller.dart';

class ListingPageView extends GetView<ListingPageController> {
  const ListingPageView({super.key});

  @override
  Widget build(BuildContext context) {
    return ModuleLandingPage(
      title: controller.title,
      subtitle: controller.subtitle,
      icon: CupertinoIcons.square_list,
      metrics: controller.metrics,
      highlights: controller.highlights,
      actions: [
        ModuleAction(
          label: 'Open Listing Admin',
          icon: CupertinoIcons.checkmark_shield,
          onPressed: () => Get.toNamed(Routes.LISTING_ADMIN),
        ),
        ModuleAction(
          label: 'View Listing Details',
          icon: CupertinoIcons.doc_text,
          onPressed: () => Get.toNamed(Routes.LISTING_DETAILS),
          isPrimary: false,
        ),
      ],
    );
  }
}
