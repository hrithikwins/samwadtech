import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../../core/entity_hub/entity_hub_config.dart';
import '../../../core/entity_hub/entity_hub_view.dart';
import '../../../core/entity_hub/entity_type.dart';
import '../controllers/gurukul_hub_controller.dart';

class GurukulHubView extends GetView<GurukulHubController> {
  const GurukulHubView({super.key});

  @override
  Widget build(BuildContext context) {
    return EntityHubView(
      config: EntityHubConfig.defaults[EntityType.gurukul]!,
    );
  }
}
