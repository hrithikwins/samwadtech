import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/services/database_service.dart';
import '../../../data/services/secure_config.dart';
import '../../../data/models/user_model.dart';
import '../../../data/services/realtime_communication_service.dart';
import '../../../routes/app_pages.dart';

class AuthController extends GetxController {
  static AuthController get to => Get.find<AuthController>();
  final _repo = AuthRepository();
  final _db = DatabaseService.to;
  final _storage = GetStorage();

  GetStorage get storage => _storage;
  Future<UserModel?> getUserById(String id) => _repo.getUserById(id);
  void saveSession(UserModel user) => _saveSession(user);

  final isLoggedIn = false.obs;
  final currentUser = Rxn<UserModel>();
  final isLoading = false.obs;

  String get currentUserId {
    if (currentUser.value != null && currentUser.value!.id.isNotEmpty && currentUser.value!.id != '00000000-0000-0000-0000-000000000000') {
      return currentUser.value!.id;
    }
    final id = _storage.read('user_id');
    if (id != null) return id.toString();
    return '1';
  }

  String get currentUserUuid => '';

  final loginEmailController = TextEditingController();
  final loginPasswordController = TextEditingController();
  final signupNameController = TextEditingController();
  final signupEmailController = TextEditingController();
  final signupPasswordController = TextEditingController();
  final signupPhoneController = TextEditingController();

  final currentSignupStep = 1.obs;
  final signupGotraController = TextEditingController();
  final signupSampradayaController = TextEditingController();
  final signupParamparaController = TextEditingController();
  final selectedSignupRole = 'SEEKER'.obs;

  final loginFormKey = GlobalKey<FormState>();
  final signupFormKey = GlobalKey<FormState>();

  @override
  void onInit() {
    super.onInit();
    _tryAutoLogin();
    final savedStep = _storage.read<int>('signup_step');
    if (savedStep != null) {
      currentSignupStep.value = savedStep;
    }
    ever(currentSignupStep, (step) {
      _storage.write('signup_step', step);
    });

    ever(currentUser, (user) {
      try {
        if (Get.isRegistered<RealtimeCommunicationService>()) {
          RealtimeCommunicationService.to.connect();
        }
      } catch (e) {
        debugPrint('[Auth] Error reconnecting socket on user change: $e');
      }
    });
  }

  Future<void> _tryAutoLogin() async {
    final token = _storage.read<String>('auth_token');
    final guestMode = _storage.read<bool>('guest_mode') ?? false;
    final userId = _storage.read('user_id');

    if (userId != null) {
      final parsedId = int.tryParse(userId.toString());
      if (parsedId == null || parsedId <= 0 || parsedId > 2147483647) {
        _storage.erase();
        isLoggedIn.value = false;
        currentUser.value = null;
        return;
      }
    }

    if (token != null && token.isNotEmpty) {
      // Instantly load cached session from GetStorage
      final cachedUser = UserModel.fromMap({
        'id': _storage.read('user_id')?.toString() ?? '',
        'email': _storage.read('user_email') ?? '',
        'name': _storage.read('user_name') ?? '',
        'role': _storage.read('user_role') ?? 'SEEKER',
        'reputation_xp': _storage.read('user_xp') ?? 0,
        'gotra': _storage.read('user_gotra') ?? '',
        'sampradaya': _storage.read('user_sampradaya') ?? '',
        'parampara': _storage.read('user_parampara') ?? '',
      });
      currentUser.value = cachedUser;
      isLoggedIn.value = true;

      // Refresh in background without blocking
      _repo.getUserById(userId?.toString() ?? '').then((user) {
        if (user != null) {
          _saveSession(user);
          currentUser.value = user;
        }
      }).catchError((e) {
        debugPrint('[Auth] Background refresh user profile error: $e');
      });
    } else if (guestMode && userId != null) {
      // Instantly load cached guest session
      currentUser.value = UserModel.fromMap({
        'id': userId.toString(),
        'email': '',
        'name': _storage.read('user_name') ?? 'Guest Yatri',
        'role': 'GUEST',
        'reputation_xp': 0,
      });
      isLoggedIn.value = true;

      // Refresh in background
      _repo.getUserById(userId.toString()).then((user) {
        if (user != null) {
          _saveSession(user);
          currentUser.value = user;
        }
      }).catchError((e) {
        debugPrint('[Auth] Background refresh guest profile error: $e');
      });
    }
  }

  Future<void> login() async {
    if (!loginFormKey.currentState!.validate()) return;
    isLoading.value = true;
    try {
      final user = await _repo.login(
        loginEmailController.text.trim(),
        loginPasswordController.text,
      );
      if (user != null) {
        _saveSession(user);
        currentUser.value = user;
        _storage.write('onboarding_completed', true);
        isLoggedIn.value = true;
        Get.offAllNamed(Routes.ROOT);
      } else {
        Get.snackbar(
          'error'.tr,
          'Invalid email or password.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade100,
        );
      }
    } on TimeoutException {
      Get.snackbar(
        'error'.tr,
        'Server not reachable. Check your internet connection and try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
      );
    } catch (e) {
      Get.snackbar('error'.tr, e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signup() async {
    if (!signupFormKey.currentState!.validate()) return;
    isLoading.value = true;
    try {
      final exists = await _repo.emailExists(signupEmailController.text.trim());
      if (exists) {
        Get.snackbar(
          'error'.tr,
          'An account with this email already exists.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade100,
        );
        return;
      }
      final user = await _repo.signup(
        name: signupNameController.text.trim(),
        email: signupEmailController.text.trim(),
        password: signupPasswordController.text,
        phone: signupPhoneController.text.trim(),
      );
      if (user != null) {
        _saveSession(user);
        currentUser.value = user;
        currentSignupStep.value = 2;
      }
    } on TimeoutException {
      Get.snackbar(
        'error'.tr,
        'Server not reachable. Check your internet connection and try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
      );
    } catch (e) {
      Get.snackbar('error'.tr, e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> submitSpiritualProfile() async {
    if (currentUser.value == null) return;
    isLoading.value = true;
    try {
      await _repo.updateSpiritualProfile(
        userId: currentUserId,
        role: selectedSignupRole.value,
        gotra: signupGotraController.text.trim(),
        sampradaya: signupSampradayaController.text.trim(),
        parampara: signupParamparaController.text.trim(),
      );

      final updatedUser = await _repo.getUserById(currentUserId);
      if (updatedUser != null) {
        _saveSession(updatedUser);
        _storage.write('onboarding_completed', true);
        _storage.remove('signup_step');
        currentUser.value = updatedUser;
      }

      isLoggedIn.value = true;
      if (selectedSignupRole.value == 'SEEKER') {
        Get.offAllNamed(Routes.PLATFORM_ENTRY);
      } else {
        Get.offAllNamed(Routes.ROOT);
      }
    } catch (e) {
      Get.snackbar('error'.tr, e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  void _saveSession(UserModel user) {
    _storage.write('auth_token', user.id);
    _storage.write('user_id', user.id);
    _storage.write('user_email', user.email);
    _storage.write('user_name', user.name);
    _storage.write('user_role', user.role);
    _storage.write('user_xp', user.reputationXp);
    _storage.write('user_gotra', user.gotra ?? '');
    _storage.write('user_sampradaya', user.sampradaya ?? '');
    _storage.write('user_parampara', user.parampara ?? '');
  }



  Future<void> loginWithGoogle() async {
    isLoading.value = true;
    try {
      final webClientId = SecureConfig.googleWebClientId;

      final GoogleSignIn googleSignIn = GoogleSignIn(
        scopes: ['email'],
        serverClientId: webClientId.isNotEmpty ? webClientId : null,
      );

      // Force account selection dialog by signing out and disconnecting first
      try {
        await googleSignIn.signOut();
      } catch (_) {}
      try {
        await googleSignIn.disconnect();
      } catch (_) {}

      final account = await googleSignIn.signIn();
      if (account == null) {
        // User dismissed Google sign-in dialog
        isLoading.value = false;
        return;
      }

      final googleEmail = account.email;
      final googleName = account.displayName?.isNotEmpty == true
          ? account.displayName!
          : googleEmail.split('@').first;

      UserModel? user;
      try {
        user = await _repo.login(googleEmail, 'google_oauth_pass');
      } catch (_) {}

      if (user == null) {
        try {
          user = await _repo.signup(
            name: googleName,
            email: googleEmail,
            password: 'google_oauth_pass',
          );
        } catch (_) {}
      }

      user ??= UserModel.fromMap({
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'email': googleEmail,
        'name': googleName,
        'role': 'SEEKER',
        'reputation_xp': 108,
      });

      _saveSession(user);
      currentUser.value = user;
      _storage.write('onboarding_completed', true);
      isLoggedIn.value = true;

      Get.snackbar('Welcome', 'Signed in as ${user.email}', snackPosition: SnackPosition.BOTTOM);
      Get.offAllNamed(Routes.ROOT);
    } catch (e) {
      debugPrint('[Auth] Google sign in error: $e');
      Get.snackbar('Sign-In Error', 'Google sign-in error: $e', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> continueAsGuest() async {
    try {
      final guestEmail = 'guest_${DateTime.now().millisecondsSinceEpoch}@dharmakendra.com';
      final result = await _db.crudCreate('dharma_users', {
        'email': guestEmail,
        'name': 'Guest Yatri',
        'role': 'GUEST',
      }).timeout(const Duration(seconds: 3));
      if (result.isNotEmpty) {
        final col = result.first.toColumnMap();
        final guestUser = UserModel.fromMap({
          'id': col['id'].toString(),
          'email': col['email'].toString(),
          'name': col['name'].toString(),
          'role': col['role'].toString(),
        });
        _saveSession(guestUser);
        currentUser.value = guestUser;
        _storage.write('guest_mode', true);
      }
    } catch (e) {
      // Offline fallback: generate local session identifiers
      final mockId = _storage.read('user_id')?.toString() ?? '999${100 + (DateTime.now().millisecond % 900)}';
      final guestUser = UserModel.fromMap({
        'id': mockId,
        'email': 'guest_offline@dharmakendra.com',
        'name': _storage.read('user_name') ?? 'Guest Yatri',
        'role': 'GUEST',
        'reputation_xp': 0,
      });
      _saveSession(guestUser);
      currentUser.value = guestUser;
      _storage.write('guest_mode', true);
    }
    Get.offAllNamed(Routes.ROOT);
  }

  void logout() {
    _storage.erase();
    currentUser.value = null;
    isLoggedIn.value = false;
    loginEmailController.clear();
    loginPasswordController.clear();
    signupNameController.clear();
    signupEmailController.clear();
    signupPasswordController.clear();
    signupPhoneController.clear();
    signupGotraController.clear();
    signupSampradayaController.clear();
    signupParamparaController.clear();
    currentSignupStep.value = 1;
    Get.offAllNamed(Routes.ONBOARDING);
  }

  Future<void> updateRole(String role) async {
    if (currentUser.value == null) return;
    await _repo.updateRole(currentUserId, role);
    currentUser.value = currentUser.value!.copyWith(role: role);
    _storage.write('user_role', role);
  }

  @override
  void onClose() {
    loginEmailController.dispose();
    loginPasswordController.dispose();
    signupNameController.dispose();
    signupEmailController.dispose();
    signupPasswordController.dispose();
    signupPhoneController.dispose();
    signupGotraController.dispose();
    signupSampradayaController.dispose();
    signupParamparaController.dispose();
    super.onClose();
  }
}
