import 'package:meta/meta.dart';

@immutable
class SemanticEntity {
  final String id;
  final String primaryOntologyEntityId;
  final List<SemanticAlias> aliases;
  final List<SemanticConcept> concepts;

  const SemanticEntity({
    required this.id,
    required this.primaryOntologyEntityId,
    this.aliases = const [],
    this.concepts = const [],
  });
}

@immutable
class SemanticConcept {
  final String id;
  final String name;
  final String description;
  final List<SemanticMeaning> meanings;

  const SemanticConcept({
    required this.id,
    required this.name,
    required this.description,
    this.meanings = const [],
  });
}

@immutable
class SemanticMeaning {
  final String id;
  final String definition;
  final String context; // Philosophical, Ritual, Historical, etc.
  final String? languageCode;

  const SemanticMeaning({
    required this.id,
    required this.definition,
    required this.context,
    this.languageCode,
  });
}

@immutable
class SemanticAlias {
  final String id;
  final String name;
  final String languageCode;
  final bool isPrimary;

  const SemanticAlias({
    required this.id,
    required this.name,
    required this.languageCode,
    this.isPrimary = false,
  });
}
