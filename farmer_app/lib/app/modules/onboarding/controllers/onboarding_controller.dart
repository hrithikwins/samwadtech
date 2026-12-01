import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:get_storage/get_storage.dart';
import 'package:crypto/crypto.dart';
import '../../../routes/app_pages.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../../core/values/localization_controller.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/services/database_service.dart';
import '../../../data/services/secure_config.dart';
import '../../../data/services/realtime_communication_service.dart';

class OnboardingController extends GetxController {
  final pageController = PageController();
  final currentPage = 0.obs;
  final totalPages = 4;

  final _authRepo = AuthRepository();

  // Google Sign-In & Smart Username Suggestions
  final googleEmail = ''.obs;
  final googleName = ''.obs;
  final googleId = ''.obs;
  final googlePhotoUrl = ''.obs;
  final isGoogleSignedIn = false.obs;
  final usernameSuggestions = <String>[].obs;
  final isCheckingUsername = false.obs;
  final isUsernameAvailable = true.obs;
  final usernameStatusMessage = ''.obs;

  final selectedLanguage = 'en_US'.obs;
  final selectedPaths = <String>[].obs;
  final selectedInterests = <String>[].obs;
  
  final usernameController = TextEditingController();
  final introducedByController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  
  final locationGranted = false.obs;
  final isLocating = false.obs;
  final isLoading = false.obs;

  // Introduction flow states
  final storage = GetStorage();
  final requestId = ''.obs;
  final introStatus = ''.obs; // pending, accepted, verifying, approved, rejected, expired
  final currentQuestion = Rxn<Map<String, dynamic>>();
  final currentQuestionStep = 1.obs;
  final isWaitingForOther = false.obs;
  final trustScore = RxnInt();
  
  final isInviterReviewMode = false.obs;
  final requesterUsername = ''.obs;
  final requesterName = ''.obs;

  @override
  void onInit() {
    super.onInit();
    final locale = Get.locale;
    if (locale != null) {
      selectedLanguage.value = '${locale.languageCode}_${locale.countryCode ?? "IN"}';
    }

    // Check if we are opening in Inviter Review Mode from notification click
    if (Get.arguments != null && Get.arguments is Map) {
      final args = Get.arguments as Map;
      if (args.containsKey('request_id')) {
        requestId.value = args['request_id'].toString();
        isInviterReviewMode.value = args['role'] == 'inviter';
        introStatus.value = 'verifying';
        _joinIntroChannel();
      }
    } else {
      // Restore introduction state for requester
      final savedId = storage.read<String>('intro_request_id');
      final savedStatus = storage.read<String>('intro_status');
      if (savedId != null && savedStatus != null && savedStatus != 'approved' && savedStatus != 'rejected') {
        requestId.value = savedId;
        introStatus.value = savedStatus;
        _joinIntroChannel();
      }
    }

    // Listen to real-time events from Phoenix socket
    ever(RealtimeCommunicationService.to.lastIntroductionEvent, _handleIntroChannelEvent);
  }

  void _joinIntroChannel() {
    if (requestId.value.isNotEmpty) {
      debugPrint('[Intro] Joining introduction channel: introduction:${requestId.value}');
      RealtimeCommunicationService.to.joinChannel("introduction:${requestId.value}");
    }
  }

  void onPageChanged(int index) {
    currentPage.value = index;
  }

  void selectLanguage(String code) {
    selectedLanguage.value = code;
    Get.find<LocalizationController>().updateLanguage(code);
  }

  void togglePath(String path) {
    if (selectedPaths.contains(path)) {
      selectedPaths.remove(path);
    } else {
      selectedPaths.add(path);
    }
  }

  void toggleInterest(String interest) {
    if (selectedInterests.contains(interest)) {
      selectedInterests.remove(interest);
    } else {
      selectedInterests.add(interest);
    }
  }

  Future<void> requestLocation() async {
    // Prominent disclosure dialog required by Google Play Location Policy
    final context = Get.context;
    bool shouldProceed = true;
    if (context != null) {
      final consent = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: const [
              Icon(Icons.location_on, color: AppColors.templeGold, size: 28),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Location Consent',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.governmentBlue),
                ),
              ),
            ],
          ),
          content: const SingleChildScrollView(
            child: Text(
              'Dharma Kendra collects your location data to discover nearby mandirs, compute accurate regional Panchang and ritual timings, and allow optional darshan co-presence with fellow seekers.\n\nYour location data is securely transmitted, never sold, and you can switch to Privacy Mode at any time.',
              style: TextStyle(fontSize: 14, height: 1.4, color: AppColors.textSecondary),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Not Now', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w600)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.governmentBlue,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('I Agree & Continue', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
      shouldProceed = consent ?? false;
    }

    if (!shouldProceed) {
      locationGranted.value = false;
      return;
    }

    isLocating.value = true;
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.always || permission == LocationPermission.whileInUse) {
        locationGranted.value = true;
      } else {
        locationGranted.value = false;
      }
    } catch (e) {
      debugPrint('Location request error: $e');
    } finally {
      isLocating.value = false;
    }
  }

  void next() {
    if (currentPage.value < totalPages - 1) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  void previous() {
    if (currentPage.value > 0) {
      pageController.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  int getPasswordStrength(String password) {
    if (password.isEmpty) return 0;
    int score = 0;
    if (password.length >= 6) score++;
    if (password.contains(RegExp(r'[A-Z]'))) score++;
    if (password.contains(RegExp(r'[0-9]'))) score++;
    if (password.contains(RegExp(r'[!@#\$&*~]'))) score++;
    return score;
  }

  // ── Google Sign-In Flow ───────────────────────────────────────────────────
  Future<void> signInWithGoogle({bool fromWelcome = false}) async {
    final webClientId = SecureConfig.googleWebClientId;
    final googleSignIn = GoogleSignIn(
      scopes: ['email', 'profile'],
      serverClientId: webClientId.isNotEmpty ? webClientId : null,
    );

    try {
      // Force account selection dialog by signing out and disconnecting first
      try {
        await googleSignIn.signOut();
      } catch (_) {}
      try {
        await googleSignIn.disconnect();
      } catch (_) {}

      isLoading.value = true;
      final account = await googleSignIn.signIn();
      if (account == null) {
        isLoading.value = false;
        return;
      }

      final email = account.email;
      final name = account.displayName ?? 'Devotee';
      final gId = account.id;
      final photo = account.photoUrl ?? '';

      googleEmail.value = email;
      googleName.value = name;
      googleId.value = gId;
      googlePhotoUrl.value = photo;
      isGoogleSignedIn.value = true;

      // Check if this Google account is already registered
      final existingUser = await _authRepo.findByEmail(email);
      if (existingUser != null) {
        final auth = Get.find<AuthController>();
        auth.saveSession(existingUser);
        auth.currentUser.value = existingUser;
        auth.isLoggedIn.value = true;
        storage.write('onboarding_completed', true);

        Get.snackbar(
          'welcome'.tr,
          'Welcome back, ${existingUser.name}!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.governmentBlue.withOpacity(0.9),
          colorText: Colors.white,
        );
        Get.offAllNamed(Routes.ROOT);
        return;
      }

      // New user: derive smart username suggestions
      _generateUsernameSuggestions(name, email);

      if (fromWelcome) {
        pageController.animateToPage(
          3,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    } catch (e) {
      debugPrint('Google Sign-In Error: $e');
      _handleDevGoogleFallback(fromWelcome: fromWelcome);
    } finally {
      isLoading.value = false;
    }
  }

  void _handleDevGoogleFallback({bool fromWelcome = false}) {
    String fallbackEmail = googleEmail.value.trim();
    if (fallbackEmail.isEmpty && Get.isRegistered<AuthController>()) {
      final auth = Get.find<AuthController>();
      fallbackEmail = auth.loginEmailController.text.trim();
      if (fallbackEmail.isEmpty && auth.currentUser.value != null) {
        fallbackEmail = auth.currentUser.value!.email;
      }
    }
    if (fallbackEmail.isEmpty) {
      fallbackEmail = storage.read<String>('user_email') ?? '';
    }
    if (fallbackEmail.isEmpty) {
      fallbackEmail = 'yatri@dharmakendra.org';
    }

    final fallbackName = googleName.value.isNotEmpty
        ? googleName.value
        : (fallbackEmail.contains('@') ? fallbackEmail.split('@').first : 'Devotee Yatri');

    googleEmail.value = fallbackEmail;
    googleName.value = fallbackName;
    googleId.value = 'google_${fallbackEmail.split('@').first.replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '')}';
    isGoogleSignedIn.value = true;
    _generateUsernameSuggestions(fallbackName, fallbackEmail);

    if (fromWelcome) {
      pageController.animateToPage(
        3,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  void _generateUsernameSuggestions(String name, String email) {
    final cleanEmailPrefix = email.split('@').first.toLowerCase().replaceAll(RegExp(r'[^a-z0-9_]'), '');
    final cleanName = name.toLowerCase().replaceAll(RegExp(r'\s+'), '_').replaceAll(RegExp(r'[^a-z0-9_]'), '');
    final base = cleanEmailPrefix.isNotEmpty ? cleanEmailPrefix : (cleanName.isNotEmpty ? cleanName : 'yatri');

    final randNum = (Random().nextInt(89) + 10).toString();
    final suggestions = <String>[
      base,
      '${base}_darshan',
      '${base}_yatri',
      '$base$randNum',
    ];

    usernameSuggestions.assignAll(suggestions.toSet().toList());
    if (usernameController.text.trim().isEmpty) {
      usernameController.text = usernameSuggestions.first;
    }
    checkUsernameAvailability(usernameController.text.trim());
  }

  Future<void> checkUsernameAvailability(String username) async {
    final clean = username.trim().toLowerCase();
    if (clean.length < 3) {
      isUsernameAvailable.value = false;
      usernameStatusMessage.value = 'Must be at least 3 characters';
      return;
    }
    isCheckingUsername.value = true;
    try {
      final exists = await _authRepo.usernameExists(clean);
      if (exists) {
        isUsernameAvailable.value = false;
        usernameStatusMessage.value = 'Username already taken';
      } else {
        isUsernameAvailable.value = true;
        usernameStatusMessage.value = 'Username available';
      }
    } catch (e) {
      isUsernameAvailable.value = true;
      usernameStatusMessage.value = '';
    } finally {
      isCheckingUsername.value = false;
    }
  }

  void selectUsernameSuggestion(String suggestion) {
    usernameController.text = suggestion;
    checkUsernameAvailability(suggestion);
  }

  Future<void> completeGoogleRegistration() async {
    final username = usernameController.text.trim().toLowerCase();
    if (username.isEmpty) {
      Get.snackbar('Error', 'Please choose a username');
      return;
    }
    if (!isUsernameAvailable.value) {
      Get.snackbar('Error', usernameStatusMessage.value);
      return;
    }

    isLoading.value = true;
    try {
      final pathRole = selectedPaths.isNotEmpty ? selectedPaths.first.toUpperCase() : 'SEEKER';
      final email = googleEmail.value.isNotEmpty
          ? googleEmail.value
          : '${username}@gmail.com';
      final displayName = googleName.value.isNotEmpty ? googleName.value : username;
      final referrer = introducedByController.text.trim();

      if (referrer.isNotEmpty) {
        // Trigger the actual Trusted Introduction Request flow
        final baseUrl = SecureConfig.getRequired('API_BASE_URL');
        final dummyPassword = 'google_oauth_${googleId.value}';
        final passwordHash = sha256.convert(utf8.encode(dummyPassword)).toString();

        final response = await http.post(
          Uri.parse('$baseUrl/api/v1/introductions/request'),
          headers: {'Content-Type': 'application/json', 'x-client': 'dharma-kendra-mobile'},
          body: jsonEncode({
            'username': username,
            'inviter_username': referrer,
            'role': pathRole,
            'password_hash': passwordHash,
            'email': email,
            'name': displayName,
          }),
        ).timeout(const Duration(seconds: 10));

        final data = jsonDecode(response.body);

        if (response.statusCode == 200 && data['success'] == true) {
          final reqId = data['request_id'].toString();
          final requesterId = data['requester_id'];

          requestId.value = reqId;
          introStatus.value = 'pending';

          // Persist local state
          storage.write('intro_request_id', reqId);
          storage.write('intro_status', 'pending');
          storage.write('intro_requester_username', username);
          storage.write('intro_inviter_username', referrer);

          // Reconnect WebSocket using the requester's actual registered user ID
          debugPrint('[WS] Reconnecting socket with registered user ID: $requesterId');
          final tempUser = UserModel(
            id: requesterId.toString(),
            email: email,
            name: displayName,
            role: pathRole,
          );
          final auth = Get.find<AuthController>();
          auth.saveSession(tempUser);
          auth.currentUser.value = tempUser;
          await RealtimeCommunicationService.to.connect();

          // Join the introduction channel
          _joinIntroChannel();
          
          return; // Stay on the screen to show pending state!
        } else {
          final error = data['error'];
          if (error == 'username_taken') {
            Get.snackbar('Error', 'This username is already taken. Please choose another.');
          } else if (error == 'inviter_not_found') {
            Get.snackbar('Error', 'Inviter username does not exist. Please check spelling.');
          } else {
            Get.snackbar('Error', 'Could not request introduction. Try again.');
          }
          return;
        }
      } else {
        // Direct Entry (No Referrer)
        final newUser = await _authRepo.signupWithGoogle(
          name: displayName,
          email: email,
          username: username,
          googleId: googleId.value,
          introducedByUsername: null,
          role: pathRole,
        );

        if (newUser != null) {
          final auth = Get.find<AuthController>();
          auth.saveSession(newUser);
          auth.currentUser.value = newUser;
          auth.isLoggedIn.value = true;
          storage.write('onboarding_completed', true);

          Get.snackbar(
            'Welcome to Darshan',
            'Your sacred profile is ready, @$username!',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: AppColors.governmentBlue.withOpacity(0.9),
            colorText: Colors.white,
          );
          Get.offAllNamed(Routes.ROOT);
        } else {
          Get.snackbar('Error', 'Registration failed. Please choose another username.');
        }
      }
    } catch (e) {
      debugPrint('Registration error: $e');
      Get.snackbar('Error', 'Network error. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  // Requester initiates the introduction request
  Future<void> requestIntroduction() async {
    final username = usernameController.text.trim();
    final inviterUsername = introducedByController.text.trim();
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    if (username.isEmpty) {
      Get.snackbar('Error', 'Please choose a username');
      return;
    }
    if (inviterUsername.isEmpty) {
      Get.snackbar('Error', 'Please enter your inviter\'s username');
      return;
    }
    if (password.isEmpty) {
      Get.snackbar('Error', 'Please enter a password');
      return;
    }
    if (password != confirmPassword) {
      Get.snackbar('Error', 'Passwords do not match');
      return;
    }
    if (getPasswordStrength(password) < 3) {
      Get.snackbar('Error', 'Password must be at least Medium strength (include uppercase, digit, and special char)');
      return;
    }

    isLoading.value = true;

    try {
      final baseUrl = SecureConfig.getRequired('API_BASE_URL');
      final pathRole = selectedPaths.isNotEmpty ? selectedPaths.first.toUpperCase() : 'SEEKER';
      final passwordHash = sha256.convert(utf8.encode(password)).toString();

      final response = await http.post(
        Uri.parse('$baseUrl/api/v1/introductions/request'),
        headers: {'Content-Type': 'application/json', 'x-client': 'dharma-kendra-mobile'},
        body: jsonEncode({
          'username': username,
          'inviter_username': inviterUsername,
          'role': pathRole,
          'password_hash': passwordHash,
        }),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        final reqId = data['request_id'].toString();
        final requesterId = data['requester_id'];

        requestId.value = reqId;
        introStatus.value = 'pending';

        // Persist local state
        storage.write('intro_request_id', reqId);
        storage.write('intro_status', 'pending');
        storage.write('intro_requester_username', username);

        // Reconnect WebSocket using the requester's actual registered user ID
        debugPrint('[WS] Reconnecting socket with registered user ID: $requesterId');
        final tempUser = UserModel(
          id: requesterId.toString(),
          email: '${username}@dharmakendra.com',
          name: username,
          role: pathRole,
        );
        final auth = Get.find<AuthController>();
        auth.saveSession(tempUser);
        auth.currentUser.value = tempUser;
        await RealtimeCommunicationService.to.connect();

        // Join the introduction channel
        _joinIntroChannel();
      } else {
        final error = data['error'];
        if (error == 'username_taken') {
          Get.snackbar('Error', 'This username is already taken. Please choose another.');
        } else if (error == 'inviter_not_found') {
          Get.snackbar('Error', 'Inviter username does not exist. Please check spelling.');
        } else {
          Get.snackbar('Error', 'Could not request introduction. Try again.');
        }
      }
    } catch (e) {
      debugPrint('Request introduction error: $e');
      Get.snackbar('Error', 'Network error. Please check your connection.');
    } finally {
      isLoading.value = false;
    }
  }

  // Inviter accepts the request to begin questionnaire
  Future<void> acceptIntroduction() async {
    isLoading.value = true;
    try {
      await RealtimeCommunicationService.to.pushRequest(
        "introduction:${requestId.value}",
        "accept_introduction",
        {},
      );
      introStatus.value = 'verifying';
    } catch (e) {
      debugPrint('Accept introduction error: $e');
      Get.snackbar('Error', 'Could not accept introduction. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  // Submit answer for the current question step
  Future<void> submitAnswer(String questionId, String optionId) async {
    isLoading.value = true;
    try {
      await RealtimeCommunicationService.to.pushRequest(
        "introduction:${requestId.value}",
        "submit_answer",
        {
          "question_id": questionId,
          "answer_id": optionId
        },
      );
    } catch (e) {
      debugPrint('Submit answer error: $e');
      Get.snackbar('Error', 'Could not submit answer. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  // Handle incoming introduction channel events
  void _handleIntroChannelEvent(Map<String, dynamic>? eventData) {
    if (eventData == null) return;

    final topic = eventData['topic'] as String;
    if (topic != "introduction:${requestId.value}") return;

    final event = eventData['event'] as String;
    final payload = eventData['payload'] as Map<String, dynamic>;

    debugPrint('[WS Intro Event] $event: $payload');

    switch (event) {
      case 'current_state':
        introStatus.value = payload['status'] ?? 'pending';
        trustScore.value = payload['score'];
        currentQuestionStep.value = payload['step'] ?? 1;
        currentQuestion.value = payload['question'] != null ? Map<String, dynamic>.from(payload['question']) : null;
        isWaitingForOther.value = payload['waiting'] ?? false;
        
        storage.write('intro_status', introStatus.value);
        if (introStatus.value == 'approved') {
          _completeOnboardingAfterApproval();
        }
        break;

      case 'introduction_accepted':
      case 'questionnaire_started':
        introStatus.value = 'verifying';
        storage.write('intro_status', 'verifying');
        break;

      case 'questionnaire_step':
        currentQuestion.value = Map<String, dynamic>.from(payload['question']);
        currentQuestionStep.value = payload['step'] ?? currentQuestionStep.value;
        isWaitingForOther.value = false;
        break;

      case 'waiting_for_other_user':
        isWaitingForOther.value = true;
        break;

      case 'verification_complete':
        introStatus.value = payload['status'];
        trustScore.value = payload['score'];
        storage.write('intro_status', introStatus.value);
        
        if (introStatus.value == 'approved') {
          _completeOnboardingAfterApproval();
        }
        break;

      case 'answer_submitted':
        // Optional: show subtle UI indicator if other user submitted
        break;
    }
  }

  // Completes onboarding locally and transitions to Root view
  void _completeOnboardingAfterApproval() async {
    isLoading.value = true;
    
    // Save location to database if location is granted
    if (locationGranted.value) {
      try {
        final pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.medium,
          timeLimit: const Duration(seconds: 5),
        );
        RealtimeCommunicationService.to.updateLocation(pos.latitude, pos.longitude, alt: pos.altitude);
      } catch (e) {
        debugPrint('Location save error: $e');
      }
    }

    final auth = Get.find<AuthController>();
    auth.storage.write('onboarding_completed', true);
    auth.storage.write('onboarding_seen', true);
    auth.storage.write('user_interests', selectedInterests.toList());
    auth.storage.write('selected_paths', selectedPaths.toList());
    auth.storage.write('selected_language', selectedLanguage.value);

    // Fetch user profile to ensure state matches
    try {
      final db = DatabaseService.to;
      final username = usernameController.text.trim();
      final result = await db.crudGet('dharma_users', queryParams: {'username': username});
      if (result.isNotEmpty) {
        final userModel = UserModel.fromMap(result.first.toColumnMap());
        auth.saveSession(userModel);
        auth.currentUser.value = userModel;
        auth.isLoggedIn.value = true;
      }
    } catch (e) {
      debugPrint('Error reloading user model: $e');
    }

    isLoading.value = false;
    
    if (isInviterReviewMode.value) {
      Get.offAllNamed(Routes.ROOT);
    } else {
      Get.offAllNamed(Routes.ROOT);
    }
  }

  @override
  void onClose() {
    pageController.dispose();
    usernameController.dispose();
    introducedByController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
