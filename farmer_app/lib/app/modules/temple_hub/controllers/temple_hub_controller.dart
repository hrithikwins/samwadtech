import '../../../core/entity_hub/entity_hub_controller.dart';
import '../../../core/entity_hub/entity_type.dart';

class TempleHubController extends EntityHubController {
  TempleHubController({required String templeId})
      : super(entityType: EntityType.temple, entityId: templeId);
}
