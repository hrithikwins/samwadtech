enum IntentType {
  informational,
  navigational,
  transactional,
  exploratory,
  unknown
}

class SearchIntent {
  final IntentType type;
  final double confidence;
  final Map<String, dynamic> detectedEntities;

  const SearchIntent({
    required this.type,
    required this.confidence,
    this.detectedEntities = const {},
  });
}

class SearchFilter {
  final String key;
  final dynamic value;
  final String operator; // '=', '!=', '>', '<', 'in', etc.

  const SearchFilter({
    required this.key,
    required this.value,
    this.operator = '=',
  });
}

class SearchContext {
  final String? userId;
  final Map<String, dynamic> location;
  final String? journeyStage;
  final Map<String, dynamic> sessionData;

  const SearchContext({
    this.userId,
    this.location = const {},
    this.journeyStage,
    this.sessionData = const {},
  });
}

class SearchQuery {
  final String id;
  final String text;
  final List<SearchFilter> filters;
  final SearchContext context;
  final SearchIntent? intent;
  final int limit;
  final int offset;

  const SearchQuery({
    required this.id,
    required this.text,
    this.filters = const [],
    required this.context,
    this.intent,
    this.limit = 20,
    this.offset = 0,
  });
}
