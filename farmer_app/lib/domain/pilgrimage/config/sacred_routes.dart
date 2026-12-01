import 'package:dharma_kendra/domain/pilgrimage/value_objects/pilgrimage_enums.dart';

class SacredRouteConfig {
  final String name;
  final String description;
  final RouteType type;
  final List<String> templeUids;

  const SacredRouteConfig({
    required this.name,
    required this.description,
    required this.type,
    required this.templeUids,
  });
}

const List<SacredRouteConfig> INITIAL_SACRED_ROUTES = [
  SacredRouteConfig(
    name: '12 Jyotirlingas',
    description: 'The twelve sacred shrines of Lord Shiva.',
    type: RouteType.thematic,
    templeUids: [
      'somnath-jyotirlinga',
      'mallikarjuna-jyotirlinga',
      'mahakaleshwar-jyotirlinga',
      'omkareshwar-jyotirlinga',
      'kedarnath-jyotirlinga',
      'bhimashankar-jyotirlinga',
      'vishwanath-jyotirlinga',
      'trimbakeshwar-jyotirlinga',
      'baidyanath-jyotirlinga',
      'nageshwar-jyotirlinga',
      'rameshwar-jyotirlinga',
      'ghrushneshwar-jyotirlinga',
    ],
  ),
  SacredRouteConfig(
    name: 'Char Dham',
    description: 'The four most holy Hindu pilgrimage sites in India.',
    type: RouteType.circuit,
    templeUids: [
      'badrinath-temple',
      'dwarka-temple',
      'puri-jagannath-temple',
      'rameshwaram-temple',
    ],
  ),
  SacredRouteConfig(
    name: 'Ashtavinayak',
    description: 'Eight temples dedicated to Lord Ganesha in Maharashtra.',
    type: RouteType.circuit,
    templeUids: [
      'moryagaon-ganapati',
      'siddhatek-ganapati',
      'pali-ganapati',
      'mahad-ganapati',
      'theur-ganapati',
      'lenyadri-ganapati',
      'ojhar-ganapati',
      'ranjangaon-ganapati',
    ],
  ),
  SacredRouteConfig(
    name: 'Sapta Puri',
    description: 'Seven holy cities in Hinduism.',
    type: RouteType.thematic,
    templeUids: [
      'ayodhya',
      'mathura',
      'haridwar',
      'varanasi',
      'kanchipuram',
      'ujjain',
      'dwarka',
    ],
  ),
];
