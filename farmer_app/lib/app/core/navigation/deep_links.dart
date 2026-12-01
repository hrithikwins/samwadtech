import 'package:get/get.dart';

class DeepLinkHandler {
  static final Map<String, DeepLinkRoute> _routes = {};

  static void register(DeepLinkRoute route) {
    _routes[route.pattern] = route;
  }

  static bool handle(String uri) {
    final parsed = Uri.tryParse(uri);
    if (parsed == null) return false;

    final path = parsed.path;
    for (final entry in _routes.entries) {
      final pattern = entry.value.pattern;
      final regex = RegExp('^${pattern.replaceAll('{id}', '([^/]+)').replaceAll('{type}', '([^/]+)')}\$');
      final match = regex.firstMatch(path);
      if (match != null) {
        final params = <String, String>{};
        final paramNames = <String>[];
        final patternParts = pattern.split('/');
        for (final part in patternParts) {
          if (part.startsWith('{') && part.endsWith('}')) {
            paramNames.add(part.substring(1, part.length - 1));
          }
        }
        for (var i = 0; i < paramNames.length; i++) {
          params[paramNames[i]] = match.group(i + 1) ?? '';
        }
        entry.value.handler(params);
        return true;
      }
    }
    return false;
  }

  static void setup() {
    register(DeepLinkRoute(
      pattern: '/hub/temple/{id}',
      handler: (params) {
        final id = params['id'] ?? '';
        Get.toNamed('/hub/temple/$id');
      },
    ));
    register(DeepLinkRoute(
      pattern: '/hub/event/{id}',
      handler: (params) {
        final id = params['id'] ?? '';
        Get.toNamed('/hub/event/$id');
      },
    ));
    register(DeepLinkRoute(
      pattern: '/hub/study-circle/{id}',
      handler: (params) {
        final id = params['id'] ?? '';
        Get.toNamed('/hub/study-circle/$id');
      },
    ));
    register(DeepLinkRoute(
      pattern: '/hub/teacher/{id}',
      handler: (params) {
        final id = params['id'] ?? '';
        Get.toNamed('/hub/teacher/$id');
      },
    ));
    register(DeepLinkRoute(
      pattern: '/hub/ashram/{id}',
      handler: (params) {
        final id = params['id'] ?? '';
        Get.toNamed('/hub/ashram/$id');
      },
    ));
    register(DeepLinkRoute(
      pattern: '/hub/gurukul/{id}',
      handler: (params) {
        final id = params['id'] ?? '';
        Get.toNamed('/hub/gurukul/$id');
      },
    ));
  }
}

class DeepLinkRoute {
  final String pattern;
  final void Function(Map<String, String> params) handler;

  const DeepLinkRoute({
    required this.pattern,
    required this.handler,
  });
}
