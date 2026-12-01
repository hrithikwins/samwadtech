import 'dart:math' as math;
import 'package:get/get.dart';
import 'database_service.dart';

enum SacredState { open, closed, arati, resting }

class SacredTimeStatus {
  final SacredState state;
  final String label;
  final String nextEvent;
  final Duration timeRemaining;

  SacredTimeStatus({
    required this.state,
    required this.label,
    required this.nextEvent,
    required this.timeRemaining,
  });
}

class SacredCityAnchor {
  final String id;
  final String displayName;
  final double lat;
  final double lon;
  final String defaultVoiceRoom;

  const SacredCityAnchor({
    required this.id,
    required this.displayName,
    required this.lat,
    required this.lon,
    required this.defaultVoiceRoom,
  });
}

class PraharaWindow {
  final String id;
  final String label;
  final int startMin;
  final int endMin;
  final SacredState state;
  final bool pardaClosed;
  final bool aartiLive;

  const PraharaWindow({
    required this.id,
    required this.label,
    required this.startMin,
    required this.endMin,
    required this.state,
    required this.pardaClosed,
    required this.aartiLive,
  });
}

class SacredLandmark {
  final String cityId;
  final String slot;
  final String landmarkId;
  final String label;
  final double xMeters;
  final double zMeters;

  const SacredLandmark({
    required this.cityId,
    required this.slot,
    required this.landmarkId,
    required this.label,
    required this.xMeters,
    required this.zMeters,
  });

  ({double lat, double lon}) get latLon =>
      SacredTimeService.local3dToLatLon(cityId, xMeters, zMeters);
}

class RoleDutySpec {
  final String dutyId;
  final String title;
  final int startMin;
  final int endMin;
  final String slot;
  final int karma;
  final int coins;
  final String networkEvent;
  final List<String> steps;

  const RoleDutySpec({
    required this.dutyId,
    required this.title,
    required this.startMin,
    required this.endMin,
    required this.slot,
    required this.karma,
    required this.coins,
    required this.networkEvent,
    required this.steps,
  });
}

class ResolvedRoleDuty {
  final String cityId;
  final String roleId;
  final String dutyId;
  final String title;
  final int startMin;
  final int endMin;
  final String slot;
  final String landmarkId;
  final String landmarkLabel;
  final double targetLat;
  final double targetLon;
  final double targetX;
  final double targetZ;
  final bool isPrep;
  final bool onTime;
  final int multiplier;
  final int karmaReward;
  final int coinsReward;
  final String networkEvent;
  final List<String> steps;
  final bool isCompleted;

  const ResolvedRoleDuty({
    required this.cityId,
    required this.roleId,
    required this.dutyId,
    required this.title,
    required this.startMin,
    required this.endMin,
    required this.slot,
    required this.landmarkId,
    required this.landmarkLabel,
    required this.targetLat,
    required this.targetLon,
    required this.targetX,
    required this.targetZ,
    required this.isPrep,
    required this.onTime,
    required this.multiplier,
    required this.karmaReward,
    required this.coinsReward,
    required this.networkEvent,
    required this.steps,
    required this.isCompleted,
  });

  String get windowText =>
      '${SacredTimeService.formatMinutes(startMin)} - ${SacredTimeService.formatMinutes(endMin)}';
}

class SacredTimeService extends GetxService {
  static SacredTimeService get to => Get.find();
  static const double timeScale = 1.0;

  static const Map<String, SacredCityAnchor> cityAnchors = {
    'vrindavan': SacredCityAnchor(
      id: 'vrindavan',
      displayName: 'Vrindavan',
      lat: 27.579978,
      lon: 77.6905025,
      defaultVoiceRoom: 'DK-VRINDAVAN-BIHARI',
    ),
    'varanasi': SacredCityAnchor(
      id: 'varanasi',
      displayName: 'Varanasi',
      lat: 25.31090,
      lon: 83.01070,
      defaultVoiceRoom: 'DK-VARANASI-KASHI',
    ),
    'ayodhya': SacredCityAnchor(
      id: 'ayodhya',
      displayName: 'Ayodhya',
      lat: 26.79220,
      lon: 82.19980,
      defaultVoiceRoom: 'DK-AYODHYA-RAM',
    ),
    'ujjain': SacredCityAnchor(
      id: 'ujjain',
      displayName: 'Ujjain',
      lat: 23.17650,
      lon: 75.78850,
      defaultVoiceRoom: 'DK-UJJAIN-MAHAKAL',
    ),
  };

  static const List<PraharaWindow> praharas = [
    PraharaWindow(id: 'brahma_muhurta_prep', label: 'Brahma Muhurta Prep', startMin: 210, endMin: 240, state: SacredState.closed, pardaClosed: true, aartiLive: false),
    PraharaWindow(id: 'mangala_aarti', label: 'Mangala Aarti', startMin: 240, endMin: 300, state: SacredState.arati, pardaClosed: false, aartiLive: true),
    PraharaWindow(id: 'pratah_darshan', label: 'Pratah Darshan', startMin: 300, endMin: 330, state: SacredState.open, pardaClosed: false, aartiLive: false),
    PraharaWindow(id: 'pratah_parikrama', label: 'Pratah Parikrama', startMin: 330, endMin: 450, state: SacredState.open, pardaClosed: false, aartiLive: false),
    PraharaWindow(id: 'shringar_aarti', label: 'Shringar Aarti', startMin: 450, endMin: 510, state: SacredState.arati, pardaClosed: false, aartiLive: true),
    PraharaWindow(id: 'morning_darshan', label: 'Morning Darshan', startMin: 510, endMin: 660, state: SacredState.open, pardaClosed: false, aartiLive: false),
    PraharaWindow(id: 'rajbhog_prep', label: 'Rajbhog Offering Prep', startMin: 660, endMin: 690, state: SacredState.open, pardaClosed: false, aartiLive: false),
    PraharaWindow(id: 'rajbhog_aarti', label: 'Rajbhog Aarti', startMin: 690, endMin: 720, state: SacredState.arati, pardaClosed: false, aartiLive: true),
    PraharaWindow(id: 'annadanam_food_time', label: 'Annadanam / Food Time', startMin: 720, endMin: 780, state: SacredState.open, pardaClosed: false, aartiLive: false),
    PraharaWindow(id: 'madhyahna_parda', label: 'Madhyahna Parda (Rest)', startMin: 780, endMin: 960, state: SacredState.resting, pardaClosed: true, aartiLive: false),
    PraharaWindow(id: 'utthapan_prep', label: 'Utthapan Prep', startMin: 960, endMin: 990, state: SacredState.closed, pardaClosed: true, aartiLive: false),
    PraharaWindow(id: 'utthapan_twilight', label: 'Utthapan & Twilight', startMin: 990, endMin: 1110, state: SacredState.open, pardaClosed: false, aartiLive: false),
    PraharaWindow(id: 'sandhya_aarti', label: 'Sandhya Aarti & Deep-Daan', startMin: 1110, endMin: 1170, state: SacredState.arati, pardaClosed: false, aartiLive: true),
    PraharaWindow(id: 'night_bhojanalaya', label: 'Night Bhojanalaya (Food Time)', startMin: 1170, endMin: 1230, state: SacredState.open, pardaClosed: false, aartiLive: false),
    PraharaWindow(id: 'shayan_aarti', label: 'Shayan Aarti', startMin: 1230, endMin: 1290, state: SacredState.arati, pardaClosed: false, aartiLive: true),
    PraharaWindow(id: 'ratri_vishram', label: 'Ratri Vishram (Night)', startMin: 1290, endMin: 1440, state: SacredState.closed, pardaClosed: true, aartiLive: false),
  ];

  static const Map<String, Map<String, SacredLandmark>> cityLandmarks = {
    'vrindavan': {
      'core': SacredLandmark(cityId: 'vrindavan', slot: 'core', landmarkId: 'bihari', label: 'Banke Bihari Sanctum', xMeters: 0.0, zMeters: 22.0),
      'ghat': SacredLandmark(cityId: 'vrindavan', slot: 'ghat', landmarkId: 'keshi_ghat', label: 'Keshi Ghat (Yamuna)', xMeters: 813.0, zMeters: -811.0),
      'bazaar': SacredLandmark(cityId: 'vrindavan', slot: 'bazaar', landmarkId: 'loi_bazar', label: 'Loi Bazaar', xMeters: 488.0, zMeters: -100.9),
      'stay': SacredLandmark(cityId: 'vrindavan', slot: 'stay', landmarkId: 'dwarka_kunj', label: 'Dwarka Kunj Ashram', xMeters: 425.1, zMeters: 513.7),
      'surya': SacredLandmark(cityId: 'vrindavan', slot: 'surya', landmarkId: 'surya', label: 'Surya Ghat (Yamuna)', xMeters: -243.1, zMeters: -125.9),
      'grove': SacredLandmark(cityId: 'vrindavan', slot: 'grove', landmarkId: 'nidhivan', label: 'Nidhivan Grove', xMeters: 450.0, zMeters: -200.0),
    },
    'varanasi': {
      'core': SacredLandmark(cityId: 'varanasi', slot: 'core', landmarkId: 'varanasi_core', label: 'Kashi Vishwanath Corridor', xMeters: 0.0, zMeters: 16.0),
      'ghat': SacredLandmark(cityId: 'varanasi', slot: 'ghat', landmarkId: 'dashashwamedh_ghat', label: 'Dashashwamedh Ghat', xMeters: 240.0, zMeters: -160.0),
      'bazaar': SacredLandmark(cityId: 'varanasi', slot: 'bazaar', landmarkId: 'godowlia_bazar', label: 'Godowlia Market Chowk', xMeters: -190.0, zMeters: -95.0),
      'stay': SacredLandmark(cityId: 'varanasi', slot: 'stay', landmarkId: 'assi_ghat', label: 'Assi Ghat & Dharamshala', xMeters: 420.0, zMeters: 310.0),
      'surya': SacredLandmark(cityId: 'varanasi', slot: 'surya', landmarkId: 'assi_ghat', label: 'Assi Ghat Surya Deck', xMeters: 420.0, zMeters: 310.0),
      'grove': SacredLandmark(cityId: 'varanasi', slot: 'grove', landmarkId: 'varanasi_core', label: 'Kashi Sanctum Courtyard', xMeters: 0.0, zMeters: 16.0),
    },
    'ayodhya': {
      'core': SacredLandmark(cityId: 'ayodhya', slot: 'core', landmarkId: 'ayodhya_core', label: 'Shri Ram Janmabhoomi', xMeters: 0.0, zMeters: 16.0),
      'ghat': SacredLandmark(cityId: 'ayodhya', slot: 'ghat', landmarkId: 'saryu_ghat', label: 'Saryu Ghat Ram Ki Paidi', xMeters: 240.0, zMeters: -320.0),
      'bazaar': SacredLandmark(cityId: 'ayodhya', slot: 'bazaar', landmarkId: 'hanuman_garhi', label: 'Hanuman Garhi & Chowk', xMeters: 210.0, zMeters: -110.0),
      'stay': SacredLandmark(cityId: 'ayodhya', slot: 'stay', landmarkId: 'kanak_bhawan', label: 'Kanak Bhawan Ashram', xMeters: -185.0, zMeters: 140.0),
      'surya': SacredLandmark(cityId: 'ayodhya', slot: 'surya', landmarkId: 'saryu_ghat', label: 'Saryu Ghat Surya Point', xMeters: 240.0, zMeters: -320.0),
      'grove': SacredLandmark(cityId: 'ayodhya', slot: 'grove', landmarkId: 'kanak_bhawan', label: 'Kanak Bhawan Courtyard', xMeters: -185.0, zMeters: 140.0),
    },
    'ujjain': {
      'core': SacredLandmark(cityId: 'ujjain', slot: 'core', landmarkId: 'ujjain_core', label: 'Mahakaleshwar Sanctum', xMeters: 0.0, zMeters: 16.0),
      'ghat': SacredLandmark(cityId: 'ujjain', slot: 'ghat', landmarkId: 'shipra_ram_ghat', label: 'Shipra Ram Ghat', xMeters: 240.0, zMeters: -160.0),
      'bazaar': SacredLandmark(cityId: 'ujjain', slot: 'bazaar', landmarkId: 'harsiddhi_chowk', label: 'Harsiddhi Bazaar', xMeters: 155.0, zMeters: 125.0),
      'stay': SacredLandmark(cityId: 'ujjain', slot: 'stay', landmarkId: 'mahakal_lok', label: 'Mahakal Lok & Pilgrim Stay', xMeters: -160.0, zMeters: 210.0),
      'surya': SacredLandmark(cityId: 'ujjain', slot: 'surya', landmarkId: 'shipra_ram_ghat', label: 'Shipra Ghat Horizon', xMeters: 240.0, zMeters: -160.0),
      'grove': SacredLandmark(cityId: 'ujjain', slot: 'grove', landmarkId: 'mahakal_lok', label: 'Mahakal Lok Precinct', xMeters: -160.0, zMeters: 210.0),
    },
  };

  static const Map<String, List<RoleDutySpec>> roleDuties = {
    'PANDIT': [
      RoleDutySpec(dutyId: 'mangala_aarti', title: 'Lead Mangala Aarti', startMin: 240, endMin: 300, slot: 'core', karma: 60, coins: 40, networkEvent: 'shankha', steps: ['Enter Sanctum courtyard before 04:00', 'Open Parda and light ghee lamps', 'Blow Shankha to wake town']),
      RoleDutySpec(dutyId: 'shringar_aarti', title: 'Offer Shringar Aarti', startMin: 450, endMin: 510, slot: 'core', karma: 50, coins: 35, networkEvent: 'aarti_bell', steps: ['Adorn altar with fresh pushpa garlands', 'Offer Shringar Aarti at 07:30', 'Distribute Charanamrit & Tulsi']),
      RoleDutySpec(dutyId: 'rajbhog_aarti', title: 'Offer Rajbhog to Deity', startMin: 690, endMin: 720, slot: 'core', karma: 55, coins: 40, networkEvent: 'aarti_bell', steps: ['Receive warm Rajbhog Thali at steps', 'Offer Bhog & ring ceremonial bell', 'Close Parda at 13:00 for rest']),
      RoleDutySpec(dutyId: 'sandhya_aarti', title: 'Lead Sandhya Deep-Daan Aarti', startMin: 1110, endMin: 1170, slot: 'ghat', karma: 60, coins: 45, networkEvent: 'shankha', steps: ['Arrive at sacred riverbank ghat by 18:30', 'Blow Shankha to gather yatris', 'Lead Deep-Daan & river aarti']),
      RoleDutySpec(dutyId: 'shayan_aarti', title: 'Perform Shayan Aarti', startMin: 1230, endMin: 1290, slot: 'core', karma: 50, coins: 30, networkEvent: 'temple_bell', steps: ['Conclude evening darshan gently', 'Offer Shayan Aarti at 20:30', 'Secure Sanctum Parda for Ratri Vishram']),
    ],
    'DEVOTEE': [
      RoleDutySpec(dutyId: 'mangala_darshan', title: 'Reach Mangala Aarti', startMin: 230, endMin: 300, slot: 'core', karma: 50, coins: 0, networkEvent: 'temple_bell', steps: ['Walk toward Sanctum courtyard before 04:00', 'Gather with pilgrims at the mandap', 'Offer pranam and ring temple bell']),
      RoleDutySpec(dutyId: 'rajbhog_darshan', title: 'Attend Rajbhog Darshan', startMin: 690, endMin: 720, slot: 'core', karma: 40, coins: 0, networkEvent: 'temple_bell', steps: ['Proceed to main temple gate by 11:30', 'Join midday kirtan & pranam', 'Observe Parda rest window']),
      RoleDutySpec(dutyId: 'annadanam_prasad', title: 'Partake in Annadanam Prasad', startMin: 720, endMin: 810, slot: 'stay', karma: 35, coins: 0, networkEvent: 'bhandara_langar_bell', steps: ['Visit Ashram Annadanam hall at noon', 'Receive hot sattvic prasad meal', 'Offer grateful seva check-in']),
      RoleDutySpec(dutyId: 'sandhya_deepdaan', title: 'Offer Sandhya Deep-Daan', startMin: 1110, endMin: 1170, slot: 'ghat', karma: 55, coins: 0, networkEvent: 'aarti_bell', steps: ['Walk to river ghat by 18:30 twilight', 'Join Sandhya aarti chanting', 'Float diya lamp on sacred water']),
    ],
    'TILAK_SEVAK': [
      RoleDutySpec(dutyId: 'dawn_tilak_setup', title: 'Dawn Chowk Tilak Setup', startMin: 225, endMin: 300, slot: 'core', karma: 40, coins: 25, networkEvent: 'pilgrim_emote_burst', steps: ['Prepare chandan & gopi tilak tray', 'Position station at Sanctum Chowk', 'Bless early Mangala pilgrims']),
      RoleDutySpec(dutyId: 'shringar_tilak', title: 'Shringar Gate Tilak Seva', startMin: 450, endMin: 540, slot: 'core', karma: 45, coins: 30, networkEvent: 'pilgrim_emote_burst', steps: ['Refresh saffron sandalwood paste', 'Greet Shringar Darshan seekers', 'Complete gate tilak seva check-in']),
      RoleDutySpec(dutyId: 'sandhya_tilak', title: 'Ghat Sandhya Tilak', startMin: 1050, endMin: 1150, slot: 'ghat', karma: 45, coins: 35, networkEvent: 'pilgrim_emote_burst', steps: ['Carry chandan basket to riverbank ghat', 'Adorn yatris arriving for aarti', 'Join evening Sankirtan check-in']),
    ],
    'E_RICKSHAW_DRIVER': [
      RoleDutySpec(dutyId: 'dawn_shuttle', title: 'Brahma Muhurta Temple Shuttle', startMin: 210, endMin: 300, slot: 'core', karma: 35, coins: 80, networkEvent: 'vehicle_horn', steps: ['Start e-rickshaw by 03:30 pickup', 'Ferry elders safely to Sanctum Gate', 'Complete dawn shuttle arrival']),
      RoleDutySpec(dutyId: 'rajbhog_shuttle', title: 'Market-to-Sanctum Shuttle', startMin: 630, endMin: 690, slot: 'bazaar', karma: 35, coins: 90, networkEvent: 'vehicle_horn', steps: ['Stage shuttle at Bazaar Chowk', 'Transport sweets & pilgrims before 11:30', 'Confirm bazaar-to-sanctum dispatch']),
      RoleDutySpec(dutyId: 'evening_ghat_shuttle', title: 'Evening Ghat Shuttle', startMin: 1080, endMin: 1170, slot: 'ghat', karma: 40, coins: 100, networkEvent: 'vehicle_horn', steps: ['Follow parikrama lane toward ghat', 'Drop twilight visitors safely before aarti', 'Log evening ghat shuttle duty']),
    ],
    'LOCAL_GUIDE': [
      RoleDutySpec(dutyId: 'morning_trail', title: 'Lead Morning Heritage Walk', startMin: 480, endMin: 660, slot: 'core', karma: 45, coins: 70, networkEvent: 'pilgrim_emote_burst', steps: ['Gather seekers at Sanctum torana', 'Narrate sthala-purana inscriptions', 'Complete heritage walk checkpoint']),
      RoleDutySpec(dutyId: 'courtyard_katha', title: 'Shaded Courtyard Discourse', startMin: 780, endMin: 960, slot: 'core', karma: 40, coins: 60, networkEvent: 'pilgrim_emote_burst', steps: ['Lead pilgrims under banyan shade during Parda', 'Share Braj & Kashi Lila-Katha stories', 'Wrap midday courtyard discourse']),
      RoleDutySpec(dutyId: 'ghat_heritage_tour', title: 'Twilight Ghat Story Trail', startMin: 990, endMin: 1110, slot: 'ghat', karma: 50, coins: 85, networkEvent: 'pilgrim_emote_burst', steps: ['Guide seekers down old stone steps', 'Explain Deep-Daan lineage at ghat', 'Transition group into Sandhya Aarti']),
    ],
    'SWEETS_SELLER': [
      RoleDutySpec(dutyId: 'morning_kitchen', title: 'Open Dawn Sweet Kitchen', startMin: 330, endMin: 450, slot: 'bazaar', karma: 35, coins: 90, networkEvent: 'pilgrim_emote_burst', steps: ['Light Bazaar Halwai stove at 05:30', 'Prepare fresh peda & makhan-mishri', 'Open morning prasad counter']),
      RoleDutySpec(dutyId: 'rajbhog_delivery', title: 'Deliver Rajbhog Thali by 11:25', startMin: 660, endMin: 685, slot: 'core', karma: 60, coins: 150, networkEvent: 'temple_bell', steps: ['Pack saffron Rajbhog thali cleanly', 'Carry offering from Bazaar to Sanctum', 'Hand over to Pandit before 11:30 aarti']),
      RoleDutySpec(dutyId: 'evening_prasad_batch', title: 'Serve Utthapan Prasad Sweets', startMin: 1050, endMin: 1140, slot: 'bazaar', karma: 40, coins: 110, networkEvent: 'pilgrim_emote_burst', steps: ['Prepare twilight thandai & peda batch', 'Serve Bazaar pilgrims heading to ghat', 'Close evening prasad stall tally']),
    ],
    'SEVA_VOLUNTEER': [
      RoleDutySpec(dutyId: 'dawn_ghat_cleanup', title: 'Dawn Ghat Cleanup Seva', startMin: 300, endMin: 420, slot: 'ghat', karma: 55, coins: 0, networkEvent: 'pilgrim_emote_burst', steps: ['Reach ghat steps after sunrise', 'Clear spent flowers for composting', 'Verify pristine riverfront steps']),
      RoleDutySpec(dutyId: 'midday_langar', title: 'Serve Annadanam Langar (12:00)', startMin: 720, endMin: 810, slot: 'stay', karma: 65, coins: 0, networkEvent: 'bhandara_langar_bell', steps: ['Coordinate leaf-plate seating at Ashram', 'Ring Annadanam Langar bell at 12:00', 'Serve warm khichdi & clean hall']),
      RoleDutySpec(dutyId: 'night_bhojanalaya', title: 'Serve Night Bhojanalaya (19:30)', startMin: 1170, endMin: 1230, slot: 'stay', karma: 55, coins: 0, networkEvent: 'bhandara_langar_bell', steps: ['Welcome returning Sandhya yatris', 'Serve evening Bhojanalaya prasad', 'Confirm final kitchen seva count']),
    ],
    'ASTROLOGER': [
      RoleDutySpec(dutyId: 'dawn_panchang', title: 'Dawn Panchang Reading', startMin: 330, endMin: 420, slot: 'core', karma: 40, coins: 100, networkEvent: 'pilgrim_emote_burst', steps: ['Consult sunrise horizon & tithi table', 'Announce Nakshatra & Shubh Muhurta', 'Log daily Panchang check-in']),
      RoleDutySpec(dutyId: 'kundali_desk', title: 'Morning Kundali Desk', startMin: 540, endMin: 720, slot: 'bazaar', karma: 45, coins: 120, networkEvent: 'pilgrim_emote_burst', steps: ['Set up Jyotish seat near Market Chowk', 'Guide pilgrims on sankalpa & Muhurta', 'Complete morning consultation window']),
      RoleDutySpec(dutyId: 'shaded_jyotish', title: 'Afternoon Jyotish Counsel', startMin: 780, endMin: 960, slot: 'core', karma: 45, coins: 110, networkEvent: 'pilgrim_emote_burst', steps: ['Move to shaded temple courtyard during Parda', 'Interpret Navagraha & Parikrama timings', 'Wrap afternoon counsel session']),
    ],
    'GUESTHOUSE_MANAGER': [
      RoleDutySpec(dutyId: 'brahma_wakeup', title: 'Ring Brahma Muhurta Wake-Up Bell', startMin: 210, endMin: 245, slot: 'stay', karma: 40, coins: 120, networkEvent: 'temple_bell', steps: ['Inspect Ashram lanterns at 03:30', 'Ring brass wake-up bell for yatris', 'Direct guests toward Sanctum darshan']),
      RoleDutySpec(dutyId: 'midday_langar_host', title: 'Host Midday Ashram Langar', startMin: 720, endMin: 810, slot: 'stay', karma: 45, coins: 180, networkEvent: 'bhandara_langar_bell', steps: ['Open cool Ashram courtyard before noon', 'Oversee prasad hospitality with volunteers', 'Complete noon bhandara log']),
      RoleDutySpec(dutyId: 'night_host', title: 'Evening Pilgrim Check-In & Meal', startMin: 1170, endMin: 1290, slot: 'stay', karma: 45, coins: 200, networkEvent: 'bhandara_langar_bell', steps: ['Check in night yatris after Sandhya Aarti', 'Ensure warm supper & drinking water', 'Secure Ashram quiet hours']),
    ],
    'TOURIST': [
      RoleDutySpec(dutyId: 'mangala_sightseeing', title: 'Experience Mangala Aarti', startMin: 240, endMin: 300, slot: 'core', karma: 35, coins: 0, networkEvent: 'temple_bell', steps: ['Reach main temple facade before dawn', 'Listen respectfully to Mangala bells', 'Mark your first heritage stamp']),
      RoleDutySpec(dutyId: 'bazaar_heritage', title: 'Capture Bazaar Heritage', startMin: 510, endMin: 660, slot: 'bazaar', karma: 35, coins: 0, networkEvent: 'pilgrim_emote_burst', steps: ['Stroll historic Bazaar artisans lane', 'Respect local crafts & prasad customs', 'Collect Bazaar heritage stamp']),
      RoleDutySpec(dutyId: 'prasad_lunch', title: 'Dine at Ashram Annadanam', startMin: 720, endMin: 810, slot: 'stay', karma: 35, coins: 0, networkEvent: 'bhandara_langar_bell', steps: ['Visit Ashram dining hall at noon', 'Experience community Annadanam', 'Log midday hospitality check-in']),
      RoleDutySpec(dutyId: 'sandhya_ghat_capture', title: 'Sandhya Aarti at Riverfront', startMin: 1110, endMin: 1170, slot: 'ghat', karma: 45, coins: 0, networkEvent: 'aarti_bell', steps: ['Arrive at sacred riverbank ghat by dusk', 'Watch flame lamps reflect on water', 'Complete evening riverfront check-in']),
    ],
  };

  final RxString activeCity = 'vrindavan'.obs;
  final RxString formattedGameTime = '09:00'.obs;
  final RxString currentPraharaId = 'morning_darshan'.obs;
  final RxString currentPraharaLabel = 'Morning Darshan'.obs;
  final RxBool pardaClosed = false.obs;
  final RxBool aartiLive = false.obs;
  final RxBool nidhivanCurfew = false.obs;
  final RxBool humanPanditActive = false.obs;
  final RxInt karmaPoints = 0.obs;
  final RxInt coinsEarned = 0.obs;
  final RxString activeRoleId = 'DEVOTEE'.obs;
  final RxSet<String> completedDutyKeys = <String>{}.obs;
  final Rxn<ResolvedRoleDuty> activeRoleDuty = Rxn<ResolvedRoleDuty>();

  int _epochOffsetMs = 0;
  double _activeTimeScale = timeScale;
  int? _testOverrideMinutes;
  bool? _serverPardaOverride;
  bool? _serverAartiOverride;
  String? _overridePraharaId;

  DatabaseService? get _dbOrNull =>
      Get.isRegistered<DatabaseService>() ? DatabaseService.to : null;

  @override
  void onInit() {
    super.onInit();
    refreshClockSnapshot();
  }

  static int computeGameSecondsFromUtc(int utcUnixMs, {int offsetMs = 0, double scale = timeScale}) {
    final scaled = ((utcUnixMs + offsetMs) * scale / 1000.0).floor();
    final mod = scaled % 86400;
    return mod < 0 ? mod + 86400 : mod;
  }

  static PraharaWindow praharaForMinutes(int gameMinutes) {
    final m = ((gameMinutes % 1440) + 1440) % 1440;
    for (final p in praharas) {
      if (m >= p.startMin && m < p.endMin) return p;
    }
    return praharas.last;
  }

  static String formatMinutes(int gameMinutes) {
    final m = ((gameMinutes % 1440) + 1440) % 1440;
    final h = (m ~/ 60).toString().padLeft(2, '0');
    final min = (m % 60).toString().padLeft(2, '0');
    return '$h:$min';
  }

  static SacredCityAnchor anchorForCity(String city) {
    return cityAnchors[city.trim().toLowerCase()] ?? cityAnchors['vrindavan']!;
  }

  static ({double lat, double lon}) local3dToLatLon(String city, double xMeters, double zMeters) {
    final anchor = anchorForCity(city);
    final cosLat = math.cos(anchor.lat * math.pi / 180.0);
    final lat = anchor.lat + (-zMeters / 111320.0);
    final lon = anchor.lon + (xMeters / (111320.0 * cosLat));
    return (lat: lat, lon: lon);
  }

  static ({double x, double z}) latLonToLocal3d(String city, double lat, double lon) {
    final anchor = anchorForCity(city);
    final cosLat = math.cos(anchor.lat * math.pi / 180.0);
    final x = (lon - anchor.lon) * 111320.0 * cosLat;
    final z = -((lat - anchor.lat) * 111320.0);
    return (x: x, z: z);
  }

  int getCurrentGameMinutes() {
    if (_testOverrideMinutes != null) return _testOverrideMinutes!;
    final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
    final secs = computeGameSecondsFromUtc(nowMs, offsetMs: _epochOffsetMs, scale: _activeTimeScale);
    return secs ~/ 60;
  }

  void setTestTimeOverride(int? gameMinutes) {
    _testOverrideMinutes = gameMinutes == null ? null : ((gameMinutes % 1440) + 1440) % 1440;
    _serverPardaOverride = null;
    _serverAartiOverride = null;
    _overridePraharaId = null;
    refreshClockSnapshot();
    refreshActiveDuty(activeRoleId.value, gameMinutesOverride: _testOverrideMinutes, city: activeCity.value);
  }

  void refreshClockSnapshot() {
    final mins = getCurrentGameMinutes();
    final p = praharaForMinutes(mins);
    if (_overridePraharaId != null && _overridePraharaId != p.id) {
      _serverPardaOverride = null;
      _serverAartiOverride = null;
      _overridePraharaId = null;
    }
    formattedGameTime.value = formatMinutes(mins);
    currentPraharaId.value = p.id;
    currentPraharaLabel.value = p.label;
    pardaClosed.value = _serverPardaOverride ?? p.pardaClosed;
    aartiLive.value = _serverAartiOverride ?? p.aartiLive;
    nidhivanCurfew.value = mins >= 1080 || mins < 240;
  }

  static SacredLandmark landmarkForCitySlot(String city, String slot) {
    final normCity = anchorForCity(city).id;
    final normSlot = slot.trim().toLowerCase();
    final cityMap = cityLandmarks[normCity] ?? cityLandmarks['vrindavan']!;
    return cityMap[normSlot] ?? cityMap['core']!;
  }

  static String dutyCompletionKey(String city, String role, String dutyId) {
    final normCity = anchorForCity(city).id;
    final normRole = role.trim().toUpperCase().isEmpty ? 'DEVOTEE' : role.trim().toUpperCase();
    return '$normCity:$normRole:${dutyId.trim()}';
  }

  ResolvedRoleDuty resolveActiveDuty(
    String role, {
    int? gameMinutesOverride,
    String? city,
  }) {
    final normCity = anchorForCity(city ?? activeCity.value).id;
    final normRole = role.trim().toUpperCase();
    final effectiveRole = roleDuties.containsKey(normRole) ? normRole : 'DEVOTEE';
    final duties = roleDuties[effectiveRole] ?? roleDuties['DEVOTEE']!;
    final rawMins = gameMinutesOverride ?? getCurrentGameMinutes();
    final mins = ((rawMins % 1440) + 1440) % 1440;

    // 1. Check active duty window (with 15m early arrival + 5m grace matching server ScheduleRegistry)
    RoleDutySpec? activeSpec;
    for (final spec in duties) {
      if (mins >= spec.startMin - 15 && mins <= spec.endMin + 5) {
        activeSpec = spec;
        break;
      }
    }

    if (activeSpec != null) {
      final lm = landmarkForCitySlot(normCity, activeSpec.slot);
      final ll = lm.latLon;
      final onTime = mins >= activeSpec.startMin - 15 && mins <= activeSpec.endMin + 5;
      final mult = onTime ? 2 : 1;
      final key = dutyCompletionKey(normCity, effectiveRole, activeSpec.dutyId);
      final done = completedDutyKeys.contains(key);
      return ResolvedRoleDuty(
        cityId: normCity,
        roleId: effectiveRole,
        dutyId: activeSpec.dutyId,
        title: activeSpec.title,
        startMin: activeSpec.startMin,
        endMin: activeSpec.endMin,
        slot: activeSpec.slot,
        landmarkId: lm.landmarkId,
        landmarkLabel: lm.label,
        targetLat: ll.lat,
        targetLon: ll.lon,
        targetX: lm.xMeters,
        targetZ: lm.zMeters,
        isPrep: false,
        onTime: onTime,
        multiplier: mult,
        karmaReward: activeSpec.karma * mult,
        coinsReward: activeSpec.coins,
        networkEvent: activeSpec.networkEvent,
        steps: activeSpec.steps,
        isCompleted: done,
      );
    }

    // 2. Off-peak fallback -> chronologically next duty as prep_<dutyId>
    RoleDutySpec nextSpec = duties.first;
    var bestDelta = 1440;
    for (final spec in duties) {
      final delta = (spec.startMin - mins) >= 0
          ? (spec.startMin - mins)
          : (spec.startMin + 1440 - mins);
      if (delta < bestDelta) {
        bestDelta = delta;
        nextSpec = spec;
      }
    }

    final prepId = 'prep_${nextSpec.dutyId}';
    final lm = landmarkForCitySlot(normCity, nextSpec.slot);
    final ll = lm.latLon;
    final key = dutyCompletionKey(normCity, effectiveRole, prepId);
    final done = completedDutyKeys.contains(key);
    return ResolvedRoleDuty(
      cityId: normCity,
      roleId: effectiveRole,
      dutyId: prepId,
      title: 'Prep: ${nextSpec.title}',
      startMin: nextSpec.startMin,
      endMin: nextSpec.endMin,
      slot: nextSpec.slot,
      landmarkId: lm.landmarkId,
      landmarkLabel: lm.label,
      targetLat: ll.lat,
      targetLon: ll.lon,
      targetX: lm.xMeters,
      targetZ: lm.zMeters,
      isPrep: true,
      onTime: false,
      multiplier: 1,
      karmaReward: 25,
      coinsReward: nextSpec.coins ~/ 2,
      networkEvent: nextSpec.networkEvent,
      steps: [
        'Travel to ${lm.label}',
        'Prepare before ${formatMinutes(nextSpec.startMin)} window',
        'Check in early to ready ${nextSpec.title}',
      ],
      isCompleted: done,
    );
  }

  ResolvedRoleDuty refreshActiveDuty(
    String role, {
    int? gameMinutesOverride,
    String? city,
  }) {
    final effectiveRole = role.trim().toUpperCase().isEmpty ? activeRoleId.value : role.trim().toUpperCase();
    activeRoleId.value = roleDuties.containsKey(effectiveRole) ? effectiveRole : 'DEVOTEE';
    final resolved = resolveActiveDuty(
      activeRoleId.value,
      gameMinutesOverride: gameMinutesOverride,
      city: city ?? activeCity.value,
    );
    final prev = activeRoleDuty.value;
    if (prev == null ||
        prev.cityId != resolved.cityId ||
        prev.roleId != resolved.roleId ||
        prev.dutyId != resolved.dutyId ||
        prev.isCompleted != resolved.isCompleted ||
        prev.onTime != resolved.onTime ||
        prev.isPrep != resolved.isPrep ||
        prev.karmaReward != resolved.karmaReward) {
      activeRoleDuty.value = resolved;
    }
    return resolved;
  }

  ({bool awarded, int karmaDelta, int coinsDelta}) awardDutyCompletion({
    required String city,
    required String role,
    required ResolvedRoleDuty duty,
    int? serverKarmaAwarded,
    int? serverCoinsAwarded,
    bool alreadyCompletedOnServer = false,
  }) {
    final key = dutyCompletionKey(city, role, duty.dutyId);
    final wasCompleted = completedDutyKeys.contains(key);
    completedDutyKeys.add(key);

    if (wasCompleted || alreadyCompletedOnServer) {
      refreshActiveDuty(role, city: city);
      return (awarded: false, karmaDelta: 0, coinsDelta: 0);
    }

    final kDelta = serverKarmaAwarded ?? duty.karmaReward;
    final cDelta = serverCoinsAwarded ?? duty.coinsReward;
    karmaPoints.value += kDelta;
    coinsEarned.value += cDelta;
    refreshActiveDuty(role, city: city);
    return (awarded: true, karmaDelta: kDelta, coinsDelta: cDelta);
  }

  void recordRemoteDutyCheckin({
    required String city,
    required String role,
    required String dutyId,
    int karmaAwarded = 0,
    int coinsAwarded = 0,
    bool alreadyCompleted = false,
  }) {
    final key = dutyCompletionKey(city, role, dutyId);
    final wasCompleted = completedDutyKeys.contains(key);
    completedDutyKeys.add(key);
    if (!wasCompleted && !alreadyCompleted && karmaAwarded > 0) {
      karmaPoints.value += karmaAwarded;
      coinsEarned.value += coinsAwarded;
    }
    refreshActiveDuty(activeRoleId.value, city: activeCity.value);
  }

  void applyServerClockPayload(Map<String, dynamic> clockPayload) {
    final scale = (clockPayload['time_scale'] as num?)?.toDouble();
    if (scale != null && scale > 0) _activeTimeScale = scale;
    final srvUtc = (clockPayload['utc_unix_ms'] as num?)?.toInt();
    final srvOffset = (clockPayload['epoch_offset_ms'] as num?)?.toInt() ?? 0;
    final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
    if (srvUtc != null) {
      _epochOffsetMs = srvOffset + (srvUtc - nowMs);
    } else if (clockPayload.containsKey('epoch_offset_ms')) {
      _epochOffsetMs = srvOffset;
    }
    final srvGameRaw = (clockPayload['game_seconds'] as num?)?.toInt();
    if (srvGameRaw != null) {
      final srvGameSec = ((srvGameRaw % 86400) + 86400) % 86400;
      final computedSec = computeGameSecondsFromUtc(
        nowMs,
        offsetMs: _epochOffsetMs,
        scale: _activeTimeScale,
      );
      var diffSec = srvGameSec - computedSec;
      if (diffSec > 43200) {
        diffSec -= 86400;
      } else if (diffSec < -43200) {
        diffSec += 86400;
      }
      if (diffSec.abs() >= 60) {
        final scaled = (nowMs + _epochOffsetMs) * _activeTimeScale / 1000.0;
        var rawMod = scaled % 86400.0;
        if (rawMod < 0) rawMod += 86400.0;
        var deltaSec = (srvGameSec + 0.5) - rawMod;
        if (deltaSec > 43200.0) {
          deltaSec -= 86400.0;
        } else if (deltaSec < -43200.0) {
          deltaSec += 86400.0;
        }
        _epochOffsetMs += (deltaSec * 1000.0 / _activeTimeScale).round();
      }
    }
    refreshClockSnapshot();
    refreshActiveDuty(activeRoleId.value, city: activeCity.value);
  }

  void applyRitualState(Map<String, dynamic> state) {
    final pId = currentPraharaId.value;
    if (state.containsKey('parda_closed')) {
      final val = state['parda_closed'] == true;
      _serverPardaOverride = val;
      _overridePraharaId = pId;
      pardaClosed.value = val;
    }
    if (state.containsKey('aarti_live')) {
      final val = state['aarti_live'] == true;
      _serverAartiOverride = val;
      _overridePraharaId = pId;
      aartiLive.value = val;
    }
    if (state.containsKey('human_pandit_active')) {
      humanPanditActive.value = state['human_pandit_active'] == true;
    }
    if (state.containsKey('nidhivan_curfew')) {
      nidhivanCurfew.value = state['nidhivan_curfew'] == true;
    }
  }

  String recommendedVoiceRoom([String? city]) {
    final c = (city ?? activeCity.value).trim().toLowerCase();
    if (c == 'vrindavan' && currentPraharaId.value == 'sandhya_aarti') {
      return 'DK-VRINDAVAN-KESHI';
    }
    return anchorForCity(c).defaultVoiceRoom;
  }

  Future<SacredTimeStatus> getSacredState(String institutionId) async {
    refreshClockSnapshot();
    final mins = getCurrentGameMinutes();
    final p = praharaForMinutes(mins);
    final remMins = (p.id == 'ratri_vishram' && mins < 210)
        ? (210 - mins)
        : (p.endMin - mins).clamp(0, 1440);
    final db = _dbOrNull;
    if (db != null) {
      try {
        final now = DateTime.now();
        final dayOfWeek = now.weekday % 7;
        await db.crudGet(
          'institution_schedules',
          queryParams: {
            'institution_id': institutionId,
            'day_of_week': dayOfWeek.toString(),
          },
        );
      } catch (_) {}
    }

    return SacredTimeStatus(
      state: pardaClosed.value
          ? SacredState.resting
          : (aartiLive.value ? SacredState.arati : SacredState.open),
      label: '${formattedGameTime.value} · ${p.label}',
      nextEvent: aartiLive.value ? 'Aarti Live' : (pardaClosed.value ? 'Sanctum Rest' : 'Darshan Open'),
      timeRemaining: Duration(minutes: remMins),
    );
  }
}
