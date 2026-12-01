import '../../../core/entity_hub/entity_hub_controller.dart';
import '../../../core/entity_hub/entity_type.dart';

class GurukulHubController extends EntityHubController {
  GurukulHubController({required String gurukulId})
      : super(entityType: EntityType.gurukul, entityId: gurukulId);
}
