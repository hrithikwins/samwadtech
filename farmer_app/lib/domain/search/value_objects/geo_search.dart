class LocationReference {
  final double latitude;
  final double longitude;
  final String? address;
  final String? placeId;

  const LocationReference({
    required this.latitude,
    required this.longitude,
    this.address,
    this.placeId,
  });
}

class RegionReference {
  final String name;
  final String? city;
  final String? state;
  final String? country;
  final List<double>? boundingBox; // [minLat, minLon, maxLat, maxLon]

  const RegionReference({
    required this.name,
    this.city,
    this.state,
    this.country,
    this.boundingBox,
  });
}

class RadiusSearch {
  final LocationReference center;
  final double radiusInKm;

  const RadiusSearch({
    required this.center,
    required this.radiusInKm,
  });
}

class GeoSearch {
  final LocationReference? point;
  final RegionReference? region;
  final RadiusSearch? radius;

  const GeoSearch({
    this.point,
    this.region,
    this.radius,
  });
}
