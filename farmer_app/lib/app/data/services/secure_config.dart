import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart';

/// Secure configuration management.
/// Validates environment, ensures no secrets are exposed in mobile app.
/// 
/// Production builds: Use `--dart-define` flags instead of .env file
/// Development builds: Uses .env file (not bundled in APK)
class SecureConfig {
  static const _requiredKeys = [
    'PHOENIX_SOCKET_URL',
    'RETICULUM_SERVER',
    'HUB_ID',
    'API_BASE_URL',
  ];

  static const _forbiddenKeys = [
    'SECRET_KEY',
    'PRIVATE_KEY',
    'API_SECRET',
  ];

  static const _optionalKeys = [
    'USE_WEBSOCKET',
    'DB_HOST',
    'DB_PORT',
    'DB_USER',
    'DB_PASSWORD',
    'DB_NAME',
    'GOOGLE_WEB_CLIENT_ID',
  ];

  /// Compile-time defines (set via --dart-define at build time)
  static const String _useWebSocket = String.fromEnvironment('USE_WEBSOCKET', defaultValue: '');
  static const String _phoenixSocketUrl = String.fromEnvironment('PHOENIX_SOCKET_URL', defaultValue: '');
  static const String _reticulumServer = String.fromEnvironment('RETICULUM_SERVER', defaultValue: '');
  static const String _hubId = String.fromEnvironment('HUB_ID', defaultValue: '');
  static const String _apiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: '');
  static const String _dbHost = String.fromEnvironment('DB_HOST', defaultValue: '');
  static const String _dbPort = String.fromEnvironment('DB_PORT', defaultValue: '');
  static const String _dbUser = String.fromEnvironment('DB_USER', defaultValue: '');
  static const String _dbPassword = String.fromEnvironment('DB_PASSWORD', defaultValue: '');
  static const String _dbName = String.fromEnvironment('DB_NAME', defaultValue: '');
  static const String _googleWebClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID', defaultValue: '');

  static bool _validated = false;
  static Map<String, String> _config = {};

  /// Load and validate environment configuration.
  /// Priority: 1) Compile-time defines (production) 2) .env file (development)
  /// Throws if critical config is missing or secrets are detected.
  static Future<Map<String, String>> loadAndValidate() async {
    if (_validated) return _config;

    // Check if compile-time defines are set (production build)
    final hasCompileTimeConfig = _phoenixSocketUrl.isNotEmpty || 
                                 _reticulumServer.isNotEmpty || 
                                 _hubId.isNotEmpty || 
                                 _apiBaseUrl.isNotEmpty;

    bool dotenvLoaded = false;
    if (!hasCompileTimeConfig) {
      // Development: try to load .env (not bundled in APK)
      try {
        await dotenv.load(fileName: '.env');
        dotenvLoaded = true;
      } catch (_) {
        if (!kReleaseMode) {
          debugPrint('[SecureConfig] Warning: .env not found, using defaults');
        }
      }
    }

    _config = <String, String>{};
    
    // Load required keys - compile-time defines take priority
    for (final key in _requiredKeys) {
      String value = '';
      
      // First try compile-time define
      switch (key) {
        case 'PHOENIX_SOCKET_URL':
          value = _phoenixSocketUrl;
          break;
        case 'RETICULUM_SERVER':
          value = _reticulumServer;
          break;
        case 'HUB_ID':
          value = _hubId;
          break;
        case 'API_BASE_URL':
          value = _apiBaseUrl;
          break;
      }
      
      // Fall back to .env if not set via compile-time
      if (value.isEmpty && dotenvLoaded) {
        value = dotenv.get(key, fallback: '');
      }
      
      if (value.isEmpty && !kReleaseMode) {
        debugPrint('[SecureConfig] Warning: $key not set, using default');
        switch (key) {
          case 'API_BASE_URL':
            value = 'http://127.0.0.1:4000';
            break;
          case 'PHOENIX_SOCKET_URL':
            value = 'wss://api.dharmakendra.com/socket';
            break;
          case 'RETICULUM_SERVER':
            value = '127.0.0.1';
            break;
          case 'HUB_ID':
            value = 'default-hub';
            break;
        }
      }
      _config[key] = value;
    }

    // Load optional keys (DB credentials, etc.)
    for (final key in _optionalKeys) {
      String value = '';
      switch (key) {
        case 'USE_WEBSOCKET':
          value = _useWebSocket;
          break;
        case 'DB_HOST':
          value = _dbHost;
          break;
        case 'DB_PORT':
          value = _dbPort;
          break;
        case 'DB_USER':
          value = _dbUser;
          break;
        case 'DB_PASSWORD':
          value = _dbPassword;
          break;
        case 'DB_NAME':
          value = _dbName;
          break;
        case 'GOOGLE_WEB_CLIENT_ID':
          value = _googleWebClientId;
          break;
      }
      if (value.isEmpty && dotenvLoaded && !kReleaseMode) {
        value = dotenv.get(key, fallback: '');
      }
      _config[key] = value;
    }

    // Check for forbidden keys (secrets that should never be in mobile app)
    if (dotenvLoaded) {
      for (final key in _forbiddenKeys) {
        final value = dotenv.get(key, fallback: '');
        if (value.isNotEmpty) {
          throw Exception(
            '[SecureConfig] SECURITY VIOLATION: $key found in environment. '
            'Mobile apps must NEVER contain database credentials or secrets. '
            'Use a backend API instead.'
          );
        }
      }
    }

    // Validate URL formats
    _validateUrls();

    _validated = true;
    debugPrint('[SecureConfig] Configuration validated successfully (compile-time: $hasCompileTimeConfig)');
    return _config;
  }

  static void _validateUrls() {
    final phoenixUrl = _config['PHOENIX_SOCKET_URL'] ?? '';
    if (phoenixUrl.isNotEmpty) {
      if (kReleaseMode && !phoenixUrl.startsWith('wss://')) {
        throw Exception('[SecureConfig] PHOENIX_SOCKET_URL must use wss:// (secure WebSocket) in release mode');
      } else if (!phoenixUrl.startsWith('wss://') && !phoenixUrl.startsWith('ws://')) {
        throw Exception('[SecureConfig] PHOENIX_SOCKET_URL must use ws:// or wss://');
      }
    }

    final apiUrl = _config['API_BASE_URL'] ?? '';
    if (apiUrl.isNotEmpty) {
      if (kReleaseMode && !apiUrl.startsWith('https://')) {
        throw Exception('[SecureConfig] API_BASE_URL must use https:// in release mode');
      } else if (!apiUrl.startsWith('https://') && !apiUrl.startsWith('http://')) {
        throw Exception('[SecureConfig] API_BASE_URL must use http:// or https://');
      }
    }
  }

  /// Get a config value (validated, no secrets)
  static String get(String key, {String fallback = ''}) {
    var value = _config[key];
    if (value == null || value.isEmpty) return fallback;
    if (!kReleaseMode && defaultTargetPlatform == TargetPlatform.android) {
      if (value.contains('localhost')) {
        value = value.replaceAll('localhost', '10.0.2.2');
      } else if (value.contains('127.0.0.1')) {
        value = value.replaceAll('127.0.0.1', '10.0.2.2');
      }
    }
    return value;
  }

  /// Convenience getter for API_BASE_URL (points to /api/v1)
  static String get apiBaseUrl {
    final base = get('API_BASE_URL', fallback: kReleaseMode ? '' : 'http://10.0.2.2:4000');
    if (base.isEmpty) {
      if (kReleaseMode) {
        throw Exception('[SecureConfig] Critical: API_BASE_URL must be specified via --dart-define in release builds.');
      }
      return 'http://10.0.2.2:4000/api/v1';
    }
    if (base.endsWith('/api/v1')) return base;
    if (base.endsWith('/')) return '${base}api/v1';
    return '$base/api/v1';
  }


  /// Convenience getter for Google OAuth Web Client ID
  static String get googleWebClientId {
    return get('GOOGLE_WEB_CLIENT_ID', fallback: '1081413768485-rs8ogj713lglhbkgk9761859jprbuv2o.apps.googleusercontent.com');
  }

  /// Get required config or throw
  static String getRequired(String key) {
    var value = _config[key];
    if (value == null || value.isEmpty) {
      throw Exception('[SecureConfig] Required config missing: $key');
    }
    if (!kReleaseMode && defaultTargetPlatform == TargetPlatform.android) {
      if (value.contains('localhost')) {
        value = value.replaceAll('localhost', '10.0.2.2');
      } else if (value.contains('127.0.0.1')) {
        value = value.replaceAll('127.0.0.1', '10.0.2.2');
      }
    }
    return value;
  }
}