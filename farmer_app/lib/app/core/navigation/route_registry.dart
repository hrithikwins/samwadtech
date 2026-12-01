import 'package:get/get.dart';
import '../entity_hub/entity_type.dart';

class RouteRegistry {
  static final Map<String, RouteDefinition> _routes = {};

  static void register(RouteDefinition definition) {
    _routes[definition.name] = definition;
  }

  static RouteDefinition? get(String name) => _routes[name];

  static List<GetPage> toGetPages() {
    return _routes.values.map((def) {
      return GetPage(
        name: def.name,
        page: def.page,
        binding: def.binding,
        transition: def.transition ?? Transition.fadeIn,
      );
    }).toList();
  }

  static String hubRoute(EntityType type, String id) {
    return '${type.routePrefix}/$id';
  }

  static void navigateToHub(EntityType type, String id, {Map<String, dynamic>? arguments}) {
    Get.toNamed(hubRoute(type, id), arguments: arguments);
  }
}

class RouteDefinition {
  final String name;
  final GetPageBuilder page;
  final Bindings? binding;
  final Transition? transition;

  const RouteDefinition({
    required this.name,
    required this.page,
    this.binding,
    this.transition,
  });
}
