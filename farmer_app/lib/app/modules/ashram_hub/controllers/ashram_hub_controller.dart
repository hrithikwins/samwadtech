import '../../../core/entity_hub/entity_hub_controller.dart';
import '../../../core/entity_hub/entity_type.dart';

class AshramHubController extends EntityHubController {
  AshramHubController({required String ashramId})
      : super(entityType: EntityType.ashram, entityId: ashramId);
}
