import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../../data/services/database_service.dart' hide Row;
import '../../../data/services/api_service.dart';
import '../../../data/services/secure_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';

class DebugView extends StatefulWidget {
  const DebugView({super.key});

  @override
  State<DebugView> createState() => _DebugViewState();
}

class _DebugViewState extends State<DebugView> {
  final _logs = <String>[];
  bool _dbConnected = false;
  int _searchResultCount = 0;
  String? _dbError;
  String? _apiError;
  String? _searchError;

  void _log(String msg) {
    setState(() => _logs.insert(0, '[${DateTime.now().toString().substring(11, 19)}] $msg'));
  }

  @override
  void initState() {
    super.initState();
    _runChecks();
  }

  Future<void> _runChecks() async {
    _checkConfig();
    await _checkDatabase();
    await _checkApi();
    await _checkSearch();
  }

  void _checkConfig() {
    final keys = [
      'PHOENIX_SOCKET_URL', 'RETICULUM_SERVER', 'HUB_ID', 'API_BASE_URL',
      'DB_HOST', 'DB_PORT', 'DB_USER', 'DB_PASSWORD', 'DB_NAME',
    ];
    _log('--- CONFIG CHECK ---');
    for (final key in keys) {
      final val = SecureConfig.get(key, fallback: '<NOT SET>');
      final display = key.contains('PASSWORD') ? val.isNotEmpty ? '****${val.substring(val.length > 4 ? val.length - 4 : 0)}' : '<EMPTY>' : val;
      _log('$key = $display');
    }
  }

  Future<void> _checkDatabase() async {
    _log('--- DB CONNECTION CHECK ---');
    try {
      final db = DatabaseService.to;
      final result = await db.crudGet('dharma_users', limit: 1).timeout(const Duration(seconds: 5));
      if (db.lastError == null) {
        _dbConnected = true;
        _dbError = null;
        _log('Connected to Database via API');
      } else {
        final lastErr = db.lastError;
        if (lastErr != null) {
          throw Exception(lastErr);
        } else {
          throw Exception('Empty response from database query');
        }
      }
    } catch (e) {
      _dbConnected = false;
      _dbError = e.toString();
      _log('DB ERROR: $e');
    }
  }

  Future<void> _checkApi() async {
    _log('--- API CHECK ---');
    try {
      final api = ApiService.to;
      final rawUrl = api.baseUrl;
      final healthUrl = rawUrl.endsWith('/v1')
          ? '${rawUrl.substring(0, rawUrl.length - 3)}/health'
          : '$rawUrl/health';
      _log('Pinging health check at $healthUrl...');
      final uri = Uri.parse(healthUrl);
      final response = await api.client.get(uri).timeout(const Duration(seconds: 5));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        _apiError = null;
        _log('API /health -> ${response.statusCode} (OK)');
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      _apiError = e.toString();
      _log('API ERROR: $e');
    }
  }

  Future<void> _checkSearch() async {
    _log('--- SEARCH CHECK ---');
    try {
      final db = DatabaseService.to;
      final result = await db.crudGet('temple_core', limit: 5);

      if (db.lastError != null) {
        throw Exception(db.lastError);
      }

      _searchResultCount = result.length;
      _searchError = null;
      _log('Search returned ${result.length} results');
      for (final row in result) {
        final data = row.toColumnMap();
        _log('  -> ${data['canonical_name']} (${data['temple_uid']})');
      }
    } catch (e) {
      _searchError = e.toString();
      _searchResultCount = 0;
      _log('SEARCH ERROR: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final blue = AppColors.governmentBlue;
    return Scaffold(
      backgroundColor: AppColors.charcoal,
      appBar: AppBar(
        title: const Text('Debug Console', style: TextStyle(color: Colors.white, fontSize: 16)),
        backgroundColor: AppColors.darkestInkBlue,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          TextButton(
            onPressed: () => _runChecks(),
            child: const Text('Refresh', style: TextStyle(color: Colors.cyanAccent, fontSize: 12)),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildStatusCards(),
          const Divider(color: Colors.white12, height: 1),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _logs.length,
              itemBuilder: (_, i) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  _logs[i],
                  style: TextStyle(
                    fontSize: 11,
                    fontFamily: 'monospace',
                    color: _logs[i].contains('ERROR')
                        ? Colors.redAccent
                        : _logs[i].contains('OK') || _logs[i].contains('Connected') || _logs[i].contains('returned')
                            ? Colors.greenAccent
                            : Colors.white70,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCards() {
    final blue = AppColors.governmentBlue;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          _statusBadge('DB', _dbConnected, _dbError),
          const SizedBox(width: 8),
          _statusBadge('API', _apiError == null, _apiError),
          const SizedBox(width: 8),
          _statusBadge('SEARCH', _searchError == null, _searchError),
          const Spacer(),
          Text(
            'v1.0',
            style: TextStyle(color: Colors.white38, fontSize: 11, fontFamily: 'monospace'),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(String label, bool ok, String? error) {
    final color = ok ? Colors.greenAccent : Colors.redAccent;
    return Tooltip(
      message: error ?? (ok ? 'OK' : 'Unknown'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withAlpha(25),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withAlpha(60)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600, fontFamily: 'monospace')),
          ],
        ),
      ),
    );
  }
}
