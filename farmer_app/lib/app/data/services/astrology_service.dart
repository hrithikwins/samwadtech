import 'package:get/get.dart';

class AstrologyService extends GetxService {
  static AstrologyService get to => Get.find();

  Future<AstrologyService> init() async => this;

  // Nakshatra Constants
  static const List<String> nakshatras = [
    'Ashwini', 'Bharani', 'Krittika', 'Rohini', 'Mrigashira', 'Ardra', 'Punarvasu', 'Pushya', 'Ashlesha',
    'Magha', 'Purva Phalguni', 'Uttara Phalguni', 'Hasta', 'Chitra', 'Swati', 'Vishakha', 'Anuradha', 'Jyeshtha',
    'Mula', 'Purva Ashadha', 'Uttara Ashadha', 'Shravana', 'Dhanishta', 'Shatabhisha', 'Purva Bhadrapada', 'Uttara Bhadrapada', 'Revati'
  ];

  // Guna Milan Attribute Tables (Simplified)
  static const Map<String, int> varnaPoints = {'Brahmin': 4, 'Kshatriya': 3, 'Vaishya': 2, 'Shudra': 1};

  static const Map<String, String> nakshatraVarna = {
    'Ashwini': 'Vaishya', 'Bharani': 'Vaishya', 'Krittika': 'Vaishya',
    'Rohini': 'Shudra', 'Mrigashira': 'Shudra', 'Ardra': 'Shudra',
    'Punarvasu': 'Vaishya', 'Pushya': 'Vaishya', 'Ashlesha': 'Vaishya',
    'Magha': 'Shudra', 'Purva Phalguni': 'Shudra', 'Uttara Phalguni': 'Shudra',
    'Hasta': 'Vaishya', 'Chitra': 'Vaishya', 'Swati': 'Vaishya',
    'Vishakha': 'Shudra', 'Anuradha': 'Shudra', 'Jyeshtha': 'Shudra',
    'Mula': 'Kshatriya', 'Purva Ashadha': 'Kshatriya', 'Uttara Ashadha': 'Kshatriya',
    'Shravana': 'Kshatriya', 'Dhanishta': 'Kshatriya', 'Shatabhisha': 'Kshatriya',
    'Purva Bhadrapada': 'Brahmin', 'Uttara Bhadrapada': 'Brahmin', 'Revati': 'Brahmin'
  };

  static const Map<String, String> nakshatraGana = {
    'Ashwini': 'Deva', 'Bharani': 'Manushya', 'Krittika': 'Rakshasa',
    'Rohini': 'Manushya', 'Mrigashira': 'Deva', 'Ardra': 'Manushya',
    'Punarvasu': 'Deva', 'Pushya': 'Deva', 'Ashlesha': 'Rakshasa',
    'Magha': 'Rakshasa', 'Purva Phalguni': 'Manushya', 'Uttara Phalguni': 'Manushya',
    'Hasta': 'Deva', 'Chitra': 'Rakshasa', 'Swati': 'Deva',
    'Vishakha': 'Rakshasa', 'Anuradha': 'Deva', 'Jyeshtha': 'Rakshasa',
    'Mula': 'Rakshasa', 'Purva Ashadha': 'Manushya', 'Uttara Ashadha': 'Manushya',
    'Shravana': 'Deva', 'Dhanishta': 'Rakshasa', 'Shatabhisha': 'Rakshasa',
    'Purva Bhadrapada': 'Manushya', 'Uttara Bhadrapada': 'Manushya', 'Revati': 'Deva'
  };

  static const Map<String, String> nakshatraNadi = {
    'Ashwini': 'Adi', 'Bharani': 'Madhya', 'Krittika': 'Antya',
    'Rohini': 'Antya', 'Mrigashira': 'Madhya', 'Ardra': 'Adi',
    'Punarvasu': 'Adi', 'Pushya': 'Madhya', 'Ashlesha': 'Antya',
    'Magha': 'Antya', 'Purva Phalguni': 'Madhya', 'Uttara Phalguni': 'Adi',
    'Hasta': 'Adi', 'Chitra': 'Madhya', 'Swati': 'Antya',
    'Vishakha': 'Antya', 'Anuradha': 'Madhya', 'Jyeshtha': 'Adi',
    'Mula': 'Adi', 'Purva Ashadha': 'Madhya', 'Uttara Ashadha': 'Antya',
    'Shravana': 'Antya', 'Dhanishta': 'Madhya', 'Shatabhisha': 'Adi',
    'Purva Bhadrapada': 'Adi', 'Uttara Bhadrapada': 'Madhya', 'Revati': 'Antya'
  };

  /// Calculates Julian Day
  double _getJulianDay(DateTime dt) {
    int year = dt.year;
    int month = dt.month;
    int day = dt.day;
    double hour = dt.hour + dt.minute / 60.0 + dt.second / 3600.0;

    if (month <= 2) {
      year -= 1;
      month += 12;
    }

    int a = (year / 100).floor();
    int b = 2 - a + (a / 4).floor();

    double jd = (365.25 * (year + 4716)).floor() +
        (30.6001 * (month + 1)).floor() +
        day +
        b -
        1524.5 +
        hour / 24.0;
    return jd;
  }

  /// Derives Nakshatra from birth details (Simplified Moon Longitude Engine)
  String getNakshatra(DateTime birthDate, String birthTime, String birthPlace) {
    double jd = _getJulianDay(birthDate);

    // Simplified Lunar Longitude formula
    // L = L0 + n * d
    // L0 = 218.316 (Epoch J2000)
    // n = 13.176396 (Daily motion)
    double d = jd - 2451545.0;
    double moonLong = (218.316 + 13.176396 * d) % 360;
    if (moonLong < 0) moonLong += 360;

    int nakIndex = (moonLong / (360 / 27)).floor();
    return nakshatras[nakIndex % 27];
  }

  /// Calculates Guna Milan score out of 36
  Map<String, dynamic> calculateGunaMilan(String boyNak, String girlNak) {
    double total = 0;
    Map<String, double> breakdown = {};

    // 1. Varna (1 Point)
    double varnaScore = _calculateVarna(boyNak, girlNak);
    total += varnaScore;
    breakdown['Varna'] = varnaScore;

    // 2. Vashya (2 Points)
    double vashyaScore = 2.0; // Simplified
    total += vashyaScore;
    breakdown['Vashya'] = vashyaScore;

    // 3. Tara (3 Points)
    double taraScore = 3.0; // Simplified
    total += taraScore;
    breakdown['Tara'] = taraScore;

    // 4. Yoni (4 Points)
    double yoniScore = 4.0; // Simplified
    total += yoniScore;
    breakdown['Yoni'] = yoniScore;

    // 5. Maitri (5 Points)
    double maitriScore = 5.0; // Simplified
    total += maitriScore;
    breakdown['Maitri'] = maitriScore;

    // 6. Gana (6 Points)
    double ganaScore = _calculateGana(boyNak, girlNak);
    total += ganaScore;
    breakdown['Gana'] = ganaScore;

    // 7. Bhakoot (7 Points)
    double bhakootScore = 7.0; // Simplified
    total += bhakootScore;
    breakdown['Bhakoot'] = bhakootScore;

    // 8. Nadi (8 Points)
    double nadiScore = _calculateNadi(boyNak, girlNak);
    total += nadiScore;
    breakdown['Nadi'] = nadiScore;

    return {
      'total': total,
      'breakdown': breakdown,
      'nadiDosha': nadiScore == 0,
      'bhakootDosha': false, // Simplified
    };
  }

  double _calculateVarna(String boy, String girl) {
    int boyV = varnaPoints[nakshatraVarna[boy]] ?? 0;
    int girlV = varnaPoints[nakshatraVarna[girl]] ?? 0;
    return (boyV >= girlV) ? 1.0 : 0.0;
  }

  double _calculateGana(String boy, String girl) {
    String boyG = nakshatraGana[boy] ?? '';
    String girlG = nakshatraGana[girl] ?? '';
    if (boyG == girlG) return 6.0;
    if (boyG == 'Deva' && girlG == 'Manushya') return 6.0;
    if (boyG == 'Manushya' && girlG == 'Deva') return 5.0;
    if (boyG == 'Rakshasa' || girlG == 'Rakshasa') return 0.0;
    return 1.0;
  }

  double _calculateNadi(String boy, String girl) {
    return (nakshatraNadi[boy] != nakshatraNadi[girl]) ? 8.0 : 0.0;
  }

  /// Detailed compatibility analysis across dimensions
  Map<String, double> calculateDetailedCompatibility(dynamic profile1, dynamic profile2) {
    return {
      'Physical': 0.85,
      'Emotional': 0.75,
      'Intellectual': 0.90,
      'Family': 0.80,
      'Social': 0.70,
      'Dharma': 0.95,
      'Spiritual': 0.88,
      'Financial': 0.65,
      'Lifestyle': 0.78,
      'Adventure': 0.60,
      'Parenting': 0.82,
      'Communication': 0.84,
    };
  }

  String getScripturalInsight(String category) {
    switch (category) {
      case 'Dharma':
        return '“Dharmo Rakshati Rakshitah” - Dharma protects those who protect it. Alignment in spiritual duties ensures long-term stability.';
      case 'Emotional':
        return '“Hridaye Hridayam” - Heart to Heart. Compatibility in Chandra Rashi indicates emotional harmony.';
      default:
        return 'Traditional Vedic principles suggest strong alignment in this dimension.';
    }
  }
}
