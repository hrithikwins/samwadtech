import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import '../../../core/widgets/module_landing_page.dart';
import '../../../routes/app_pages.dart';
import '../controllers/events_programs_controller.dart';

class EventsProgramsView extends GetView<EventsProgramsController> {
  const EventsProgramsView({super.key});

  @override
  Widget build(BuildContext context) {
    return ModuleLandingPage(
      title: controller.title,
      subtitle: controller.subtitle,
      icon: CupertinoIcons.calendar,
      metrics: controller.metrics,
      highlights: controller.highlights,
      actions: [
        ModuleAction(
          label: 'Coordinate Volunteers',
          icon: CupertinoIcons.hand_raised,
          onPressed: () => Get.toNamed(Routes.VOLUNTEER_POOL),
        ),
        backAction(),
      ],
    );
  }
}
