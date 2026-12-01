class UserModel {
  final String id;
  final String email;
  final String name;
  final String role;
  final String category;
  final String? phone;
  final int reputationXp;
  final DateTime createdAt;
  final String? gotra;
  final String? sampradaya;
  final String? parampara;
  final bool isVerified;
  final String? username;

  // Passport & Profile details
  final DateTime? dateOfBirth;
  final String? gender;
  final String? maritalStatus;
  final String? occupation;
  final String? biography;
  final List<String> languagesSpoken;
  final String? country;
  final String? state;
  final String? district;
  final String? city;
  final String? pincode;
  final String? address;
  final String? guruName;
  final List<String> spiritualInterests;
  final String? dailySadhana;
  final List<String> favoriteScriptures;
  final List<String> templeAffiliations;
  final List<String> volunteerInterests;
  final String? website;
  final String? instagram;
  final String? xTwitter;
  final String? linkedin;
  final String? youtube;
  final String profileVisibility;
  final String accountType;
  final String? passportNumber;
  final String verificationLevel;
  final bool onboardingCompleted;
  final String? recoveryEmail;
  final String? emergencyContact;
  final int profileCompletionScore;
  final int passportQualityScore;
  final int badgeCount;

  // Extension points for Future Dharma Identity Platform
  final List<String> activePersonas;
  final List<String> memberships;
  final List<String> serviceProfiles;
  final List<String> organizations;
  final Map<String, dynamic> achievements;
  final Map<String, int> granularReputation;
  final Map<String, dynamic> progress;
  final List<String> contributionHistory;

  UserModel({
    required this.id,
    required this.email,
    required this.name,
    this.role = 'SEEKER',
    this.category = 'standard',
    this.phone,
    this.reputationXp = 0,
    DateTime? createdAt,
    this.gotra,
    this.sampradaya,
    this.parampara,
    this.isVerified = false,
    this.username,
    this.dateOfBirth,
    this.gender,
    this.maritalStatus,
    this.occupation,
    this.biography,
    this.languagesSpoken = const [],
    this.country,
    this.state,
    this.district,
    this.city,
    this.pincode,
    this.address,
    this.guruName,
    this.spiritualInterests = const [],
    this.dailySadhana,
    this.favoriteScriptures = const [],
    this.templeAffiliations = const [],
    this.volunteerInterests = const [],
    this.website,
    this.instagram,
    this.xTwitter,
    this.linkedin,
    this.youtube,
    this.profileVisibility = 'public',
    this.accountType = 'individual',
    this.passportNumber,
    this.verificationLevel = 'L1',
    this.onboardingCompleted = false,
    this.recoveryEmail,
    this.emergencyContact,
    this.profileCompletionScore = 0,
    this.passportQualityScore = 0,
    this.badgeCount = 0,
    this.activePersonas = const [],
    this.memberships = const [],
    this.serviceProfiles = const [],
    this.organizations = const [],
    this.achievements = const {},
    this.granularReputation = const {},
    this.progress = const {},
    this.contributionHistory = const [],
  }) : createdAt = createdAt ?? DateTime.now();

  factory UserModel.fromMap(Map<String, dynamic> map) {
    DateTime? dob;
    if (map['date_of_birth'] != null) {
      dob = DateTime.tryParse(map['date_of_birth'].toString());
    }

    List<String> parseList(dynamic val) {
      if (val == null) return [];
      if (val is List) return val.map((e) => e.toString()).toList();
      if (val is String) {
        // Handle postgres array formatted string like "{value1,value2}"
        var clean = val.trim();
        if (clean.startsWith('{') && clean.endsWith('}')) {
          clean = clean.substring(1, clean.length - 1);
        }
        if (clean.isEmpty) return [];
        return clean.split(',').map((e) => e.trim().replaceAll('"', '')).toList();
      }
      return [];
    }

    return UserModel(
      id: map['id']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      role: map['role']?.toString() ?? 'SEEKER',
      category: map['category']?.toString() ?? 'standard',
      phone: map['phone']?.toString(),
      reputationXp: int.tryParse(map['reputation_xp']?.toString() ?? '0') ?? 0,
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
      gotra: map['gotra']?.toString(),
      sampradaya: map['sampradaya']?.toString(),
      parampara: map['parampara']?.toString(),
      isVerified: map['is_verified'] == true || map['is_verified'] == 1 || map['is_verified'].toString() == 'true',
      username: map['username']?.toString(),
      dateOfBirth: dob,
      gender: map['gender']?.toString(),
      maritalStatus: map['marital_status']?.toString(),
      occupation: map['occupation']?.toString(),
      biography: map['biography']?.toString(),
      languagesSpoken: parseList(map['languages_spoken']),
      country: map['country']?.toString(),
      state: map['state']?.toString(),
      district: map['district']?.toString(),
      city: map['city']?.toString(),
      pincode: map['pincode']?.toString(),
      address: map['address']?.toString(),
      guruName: map['guru_name']?.toString(),
      spiritualInterests: parseList(map['spiritual_interests']),
      dailySadhana: map['daily_sadhana']?.toString(),
      favoriteScriptures: parseList(map['favorite_scriptures']),
      templeAffiliations: parseList(map['temple_affiliations']),
      volunteerInterests: parseList(map['volunteer_interests']),
      website: map['website']?.toString(),
      instagram: map['instagram']?.toString(),
      xTwitter: map['x_twitter']?.toString(),
      linkedin: map['linkedin']?.toString(),
      youtube: map['youtube']?.toString(),
      profileVisibility: map['profile_visibility']?.toString() ?? 'public',
      accountType: map['account_type']?.toString() ?? 'individual',
      passportNumber: map['passport_number']?.toString(),
      verificationLevel: map['verification_level']?.toString() ?? 'L1',
      onboardingCompleted: map['onboarding_completed'] == true || map['onboarding_completed'] == 1 || map['onboarding_completed'].toString() == 'true',
      recoveryEmail: map['recovery_email']?.toString(),
      emergencyContact: map['emergency_contact']?.toString(),
      profileCompletionScore: int.tryParse(map['profile_completion_score']?.toString() ?? '0') ?? 0,
      passportQualityScore: int.tryParse(map['passport_quality_score']?.toString() ?? '0') ?? 0,
      badgeCount: int.tryParse(map['badge_count']?.toString() ?? '0') ?? 0,

      // Safely extracting extension fields if they exist
      activePersonas: (map['active_personas'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      memberships: (map['memberships'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      serviceProfiles: (map['service_profiles'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      organizations: (map['organizations'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      achievements: map['achievements'] as Map<String, dynamic>? ?? {},
      granularReputation: (map['granular_reputation'] as Map<String, dynamic>?)?.map((k, v) => MapEntry(k, int.tryParse(v.toString()) ?? 0)) ?? {},
      progress: map['progress'] as Map<String, dynamic>? ?? {},
      contributionHistory: (map['contribution_history'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'email': email,
        'name': name,
        'role': role,
        'category': category,
        'phone': phone,
        'reputation_xp': reputationXp,
        'created_at': createdAt.toIso8601String(),
        'gotra': gotra,
        'sampradaya': sampradaya,
        'parampara': parampara,
        'is_verified': isVerified,
        'username': username,
        'date_of_birth': dateOfBirth?.toIso8601String().substring(0, 10),
        'gender': gender,
        'marital_status': maritalStatus,
        'occupation': occupation,
        'biography': biography,
        'languages_spoken': languagesSpoken,
        'country': country,
        'state': state,
        'district': district,
        'city': city,
        'pincode': pincode,
        'address': address,
        'guru_name': guruName,
        'spiritual_interests': spiritualInterests,
        'daily_sadhana': dailySadhana,
        'favorite_scriptures': favoriteScriptures,
        'temple_affiliations': templeAffiliations,
        'volunteer_interests': volunteerInterests,
        'website': website,
        'instagram': instagram,
        'x_twitter': xTwitter,
        'linkedin': linkedin,
        'youtube': youtube,
        'profile_visibility': profileVisibility,
        'account_type': accountType,
        'passport_number': passportNumber,
        'verification_level': verificationLevel,
        'onboarding_completed': onboardingCompleted,
        'recovery_email': recoveryEmail,
        'emergency_contact': emergencyContact,
        'profile_completion_score': profileCompletionScore,
        'passport_quality_score': passportQualityScore,
        'badge_count': badgeCount,
        'active_personas': activePersonas,
        'memberships': memberships,
        'service_profiles': serviceProfiles,
        'organizations': organizations,
        'achievements': achievements,
        'granular_reputation': granularReputation,
        'progress': progress,
        'contribution_history': contributionHistory,
      };

  UserModel copyWith({
    String? id,
    String? email,
    String? name,
    String? role,
    String? category,
    String? phone,
    int? reputationXp,
    String? gotra,
    String? sampradaya,
    String? parampara,
    bool? isVerified,
    String? username,
    DateTime? dateOfBirth,
    String? gender,
    String? maritalStatus,
    String? occupation,
    String? biography,
    List<String>? languagesSpoken,
    String? country,
    String? state,
    String? district,
    String? city,
    String? pincode,
    String? address,
    String? guruName,
    List<String>? spiritualInterests,
    String? dailySadhana,
    List<String>? favoriteScriptures,
    List<String>? templeAffiliations,
    List<String>? volunteerInterests,
    String? website,
    String? instagram,
    String? xTwitter,
    String? linkedin,
    String? youtube,
    String? profileVisibility,
    String? accountType,
    String? passportNumber,
    String? verificationLevel,
    bool? onboardingCompleted,
    String? recoveryEmail,
    String? emergencyContact,
    int? profileCompletionScore,
    int? passportQualityScore,
    int? badgeCount,
    List<String>? activePersonas,
    List<String>? memberships,
    List<String>? serviceProfiles,
    List<String>? organizations,
    Map<String, dynamic>? achievements,
    Map<String, int>? granularReputation,
    Map<String, dynamic>? progress,
    List<String>? contributionHistory,
  }) =>
      UserModel(
        id: id ?? this.id,
        email: email ?? this.email,
        name: name ?? this.name,
        role: role ?? this.role,
        category: category ?? this.category,
        phone: phone ?? this.phone,
        reputationXp: reputationXp ?? this.reputationXp,
        createdAt: createdAt,
        gotra: gotra ?? this.gotra,
        sampradaya: sampradaya ?? this.sampradaya,
        parampara: parampara ?? this.parampara,
        isVerified: isVerified ?? this.isVerified,
        username: username ?? this.username,
        dateOfBirth: dateOfBirth ?? this.dateOfBirth,
        gender: gender ?? this.gender,
        maritalStatus: maritalStatus ?? this.maritalStatus,
        occupation: occupation ?? this.occupation,
        biography: biography ?? this.biography,
        languagesSpoken: languagesSpoken ?? this.languagesSpoken,
        country: country ?? this.country,
        state: state ?? this.state,
        district: district ?? this.district,
        city: city ?? this.city,
        pincode: pincode ?? this.pincode,
        address: address ?? this.address,
        guruName: guruName ?? this.guruName,
        spiritualInterests: spiritualInterests ?? this.spiritualInterests,
        dailySadhana: dailySadhana ?? this.dailySadhana,
        favoriteScriptures: favoriteScriptures ?? this.favoriteScriptures,
        templeAffiliations: templeAffiliations ?? this.templeAffiliations,
        volunteerInterests: volunteerInterests ?? this.volunteerInterests,
        website: website ?? this.website,
        instagram: instagram ?? this.instagram,
        xTwitter: xTwitter ?? this.xTwitter,
        linkedin: linkedin ?? this.linkedin,
        youtube: youtube ?? this.youtube,
        profileVisibility: profileVisibility ?? this.profileVisibility,
        accountType: accountType ?? this.accountType,
        passportNumber: passportNumber ?? this.passportNumber,
        verificationLevel: verificationLevel ?? this.verificationLevel,
        onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
        recoveryEmail: recoveryEmail ?? this.recoveryEmail,
        emergencyContact: emergencyContact ?? this.emergencyContact,
        profileCompletionScore: profileCompletionScore ?? this.profileCompletionScore,
        passportQualityScore: passportQualityScore ?? this.passportQualityScore,
        badgeCount: badgeCount ?? this.badgeCount,
        activePersonas: activePersonas ?? this.activePersonas,
        memberships: memberships ?? this.memberships,
        serviceProfiles: serviceProfiles ?? this.serviceProfiles,
        organizations: organizations ?? this.organizations,
        achievements: achievements ?? this.achievements,
        granularReputation: granularReputation ?? this.granularReputation,
        progress: progress ?? this.progress,
        contributionHistory: contributionHistory ?? this.contributionHistory,
      );
}
