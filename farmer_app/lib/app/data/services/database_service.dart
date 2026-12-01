import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import 'realtime_communication_service.dart';
import 'secure_config.dart';

class DatabaseService extends GetxService {
  static DatabaseService get to => Get.find();

  String? lastError;

  Future<DatabaseService> init() async {
    return this;
  }

  bool get _useWebSocket => SecureConfig.get('USE_WEBSOCKET', fallback: 'true') == 'true';
  String get _baseUrl => SecureConfig.getRequired('API_BASE_URL');

  http.Client client = http.Client();

  // ── REST CRUD Client ───────────────────────────────────

  Future<dynamic> _makeCrudRequest(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParams,
  }) async {
    var uri = Uri.parse('$_baseUrl$path');
    if (queryParams != null && queryParams.isNotEmpty) {
      uri = uri.replace(queryParameters: queryParams);
    }
    final request = http.Request(method, uri)
      ..headers['Content-Type'] = 'application/json'
      ..headers['Accept'] = 'application/json'
      ..headers['x-client'] = 'dharma-kendra-mobile';

    if (body != null) {
      request.body = jsonEncode(body);
    }

    final response = await client.send(request).timeout(const Duration(seconds: 10));
    final respBody = await response.stream.bytesToString();
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (respBody.isEmpty) return {'success': true};
      return jsonDecode(respBody);
    }
    throw Exception('HTTP ${response.statusCode}: $respBody');
  }

  Future<Result> crudGet(
    String table, {
    Map<String, dynamic>? queryParams,
    int? limit,
    int? offset,
  }) async {
    lastError = null;
    try {
      final Map<String, String> stringParams = {};
      if (queryParams != null) {
        queryParams.forEach((key, value) {
          if (value != null) stringParams[key] = value.toString();
        });
      }
      if (limit != null) stringParams['limit'] = limit.toString();
      if (offset != null) stringParams['offset'] = offset.toString();

      final data = await _makeCrudRequest('GET', '/api/v1/crud/$table', queryParams: stringParams);
      return Result(_parseRows(data));
    } catch (e) {
      lastError = e.toString();
      Get.log('DatabaseService crudGet Error: $e');
      return Result([]);
    }
  }

  List<DbRow> _parseRows(dynamic data) {
    if (data == null) return [];

    if (data is List) {
      return data.map((item) {
        if (item is Map<String, dynamic>) {
          return DbRow(item.values.toList(), Map<String, dynamic>.from(item));
        } else if (item is Map) {
          final map = Map<String, dynamic>.from(item);
          return DbRow(map.values.toList(), map);
        } else if (item is List) {
          return DbRow(item, {});
        }
        return DbRow([item], {});
      }).toList();
    }

    if (data is Map<String, dynamic>) {
      if (data.containsKey('data') && data['data'] is List) {
        return _parseRows(data['data']);
      }
      if (data.containsKey('items') && data['items'] is List) {
        return _parseRows(data['items']);
      }
      if (data.containsKey('result') && data['result'] is List) {
        return _parseRows(data['result']);
      }

      if (data.containsKey('rows') || data.containsKey('columns')) {
        final List<dynamic> columns = data['columns'] as List<dynamic>? ?? [];
        final List<dynamic> rows = data['rows'] as List<dynamic>? ?? [];
        return rows.map((row) {
          if (row is Map<String, dynamic>) {
            return DbRow(row.values.toList(), row);
          } else if (row is Map) {
            final map = Map<String, dynamic>.from(row);
            return DbRow(map.values.toList(), map);
          }
          final List<dynamic> rowValues = row as List<dynamic>;
          final Map<String, dynamic> colMap = {};
          for (int i = 0; i < columns.length; i++) {
            if (i < rowValues.length) {
              colMap[columns[i].toString()] = rowValues[i];
            }
          }
          return DbRow(rowValues, colMap);
        }).toList();
      }

      return [DbRow(data.values.toList(), data)];
    }

    return [];
  }

  Future<Result> crudGetById(String table, dynamic id) async {
    lastError = null;
    try {
      final data = await _makeCrudRequest('GET', '/api/v1/crud/$table/$id');
      return Result(_parseRows(data));
    } catch (e) {
      lastError = e.toString();
      Get.log('DatabaseService crudGetById Error: $e');
      return Result([]);
    }
  }

  Future<int> crudCount(String table, {Map<String, dynamic>? queryParams}) async {
    lastError = null;
    try {
      final Map<String, String> stringParams = {};
      if (queryParams != null) {
        queryParams.forEach((key, value) {
          if (value != null) stringParams[key] = value.toString();
        });
      }
      final data = await _makeCrudRequest('GET', '/api/v1/crud/$table/count', queryParams: stringParams);
      return data['count'] as int? ?? 0;
    } catch (e) {
      lastError = e.toString();
      Get.log('DatabaseService crudCount Error: $e');
      return 0;
    }
  }

  Future<Result> crudCreate(String table, Map<String, dynamic> data) async {
    lastError = null;
    try {
      final res = await _makeCrudRequest('POST', '/api/v1/crud/$table', body: data);
      return Result(_parseRows(res));
    } catch (e) {
      lastError = e.toString();
      Get.log('DatabaseService crudCreate Error: $e');
      return Result([]);
    }
  }

  Future<Result> crudUpdate(String table, dynamic id, Map<String, dynamic> data) async {
    lastError = null;
    try {
      final res = await _makeCrudRequest('PUT', '/api/v1/crud/$table/$id', body: data);
      return Result(_parseRows(res));
    } catch (e) {
      lastError = e.toString();
      Get.log('DatabaseService crudUpdate Error: $e');
      return Result([]);
    }
  }

  Future<bool> crudDelete(String table, dynamic id) async {
    lastError = null;
    try {
      await _makeCrudRequest('DELETE', '/api/v1/crud/$table/$id');
      return true;
    } catch (e) {
      lastError = e.toString();
      Get.log('DatabaseService crudDelete Error: $e');
      return false;
    }
  }

  Future<bool> crudDeleteWhere(String table, Map<String, dynamic> queryParams) async {
    lastError = null;
    try {
      final Map<String, String> stringParams = {};
      queryParams.forEach((key, value) {
        if (value != null) stringParams[key] = value.toString();
      });
      await _makeCrudRequest('DELETE', '/api/v1/crud/$table', queryParams: stringParams);
      return true;
    } catch (e) {
      lastError = e.toString();
      Get.log('DatabaseService crudDeleteWhere Error: $e');
      return false;
    }
  }

  // ── SQL to REST CRUD Translation ───────────────────────

  static List<String> _splitRespectingQuotes(String input, [String delimiter = ',']) {
    final List<String> parts = [];
    final sb = StringBuffer();
    bool inSingle = false;
    bool inDouble = false;

    for (int i = 0; i < input.length; i++) {
      final ch = input[i];
      if (ch == "'" && !inDouble) {
        inSingle = !inSingle;
        sb.write(ch);
      } else if (ch == '"' && !inSingle) {
        inDouble = !inDouble;
        sb.write(ch);
      } else if (ch == delimiter && !inSingle && !inDouble) {
        parts.add(sb.toString().trim());
        sb.clear();
      } else {
        sb.write(ch);
      }
    }
    if (sb.isNotEmpty) {
      parts.add(sb.toString().trim());
    }
    return parts;
  }

  dynamic _resolveValue(
    String rawVal, {
    Map<String, dynamic>? substitutionValues,
    List<dynamic>? parameters,
  }) {
    final trimmed = rawVal.trim();
    if (trimmed.toUpperCase() == 'CURRENT_TIMESTAMP' || trimmed.toUpperCase() == 'NOW()') {
      return DateTime.now().toUtc().toIso8601String();
    }

    if (trimmed.contains('::')) {
      final beforeCast = trimmed.split('::').first.trim();
      return _resolveValue(beforeCast, substitutionValues: substitutionValues, parameters: parameters);
    }

    final paramMatch = RegExp(r'^\$(\d+)$').firstMatch(trimmed);
    if (paramMatch != null) {
      final index = int.parse(paramMatch.group(1)!) - 1;
      if (parameters != null && index >= 0 && index < parameters.length) {
        return parameters[index];
      }
      return null;
    }

    if (trimmed.startsWith('@')) {
      final key = trimmed.substring(1);
      if (substitutionValues != null && substitutionValues.containsKey(key)) {
        return substitutionValues[key];
      }
      return null;
    }

    if (trimmed.toLowerCase() == 'true') return true;
    if (trimmed.toLowerCase() == 'false') return false;

    if ((trimmed.startsWith("'") && trimmed.endsWith("'")) ||
        (trimmed.startsWith('"') && trimmed.endsWith('"'))) {
      return trimmed.substring(1, trimmed.length - 1);
    }

    if (int.tryParse(trimmed) != null) return int.parse(trimmed);
    if (double.tryParse(trimmed) != null) return double.parse(trimmed);

    return trimmed;
  }

  int? _resolveNumber(
    String token, {
    Map<String, dynamic>? substitutionValues,
    List<dynamic>? parameters,
  }) {
    final val = _resolveValue(token, substitutionValues: substitutionValues, parameters: parameters);
    if (val is int) return val;
    if (val is String) return int.tryParse(val);
    return null;
  }

  Map<String, dynamic> _extractWhereFilters(
    String? whereClause, {
    Map<String, dynamic>? substitutionValues,
    List<dynamic>? parameters,
  }) {
    final Map<String, dynamic> filters = {};
    if (whereClause == null || whereClause.trim().isEmpty) return filters;

    final parts = whereClause.split(RegExp(r'\bAND\b', caseSensitive: false));
    for (var part in parts) {
      final trimmedPart = part.trim();
      if (trimmedPart == '1=1' || trimmedPart == '1 = 1') continue;

      final lowerMatch = RegExp(
        r'LOWER\s*\(\s*(?:[a-zA-Z0-9_]+\.)?["`]?([a-zA-Z0-9_]+)["`]?\s*\)\s*=\s*(?:LOWER\s*\(\s*)?([^\s),]+)(?:\s*\))?',
        caseSensitive: false,
      ).firstMatch(trimmedPart);

      if (lowerMatch != null) {
        final col = lowerMatch.group(1)!;
        final rawVal = lowerMatch.group(2)!.trim();
        final resolved = _resolveValue(rawVal, substitutionValues: substitutionValues, parameters: parameters);
        if (resolved != null) {
          filters[col] = resolved.toString().toLowerCase();
        }
        continue;
      }

      final eqMatch = RegExp(
        r'(?:[a-zA-Z0-9_]+\.)?["`]?([a-zA-Z0-9_]+)["`]?\s*=\s*(?:CAST\()?([^\s),]+)',
        caseSensitive: false,
      ).firstMatch(trimmedPart);

      if (eqMatch != null) {
        final col = eqMatch.group(1)!;
        final rawVal = eqMatch.group(2)!.trim();
        final resolved = _resolveValue(rawVal, substitutionValues: substitutionValues, parameters: parameters);
        if (resolved != null) {
          filters[col] = resolved;
        }
      }
    }
    return filters;
  }

  Future<Result?> _tryExecuteAsCrud(
    String sql, {
    Map<String, dynamic>? substitutionValues,
    List<dynamic>? parameters,
  }) async {
    final trimmed = sql.trim().replaceAll(RegExp(r';\s*$'), '');

    // Ignore multi-table joins
    if (trimmed.toUpperCase().contains(' JOIN ')) {
      return null;
    }

    // 1. SELECT COUNT(*) ... FROM <table> [WHERE ...]
    final countMatch = RegExp(
      r'^\s*SELECT\s+COUNT\s*\([^)]*\)\s*(?:AS\s+\w+\s*)?FROM\s+["`]?([a-zA-Z0-9_]+)["`]?(?:\s+[a-zA-Z0-9_]+)?(?:\s+WHERE\s+(.*?))?$',
      caseSensitive: false,
      dotAll: true,
    ).firstMatch(trimmed);

    if (countMatch != null) {
      final table = countMatch.group(1)!;
      final whereClause = countMatch.group(2);
      final filters = _extractWhereFilters(whereClause, substitutionValues: substitutionValues, parameters: parameters);
      final count = await crudCount(table, queryParams: filters);
      return Result([
        DbRow([count], {'count': count})
      ]);
    }

    // 2. SELECT ... FROM <table> [WHERE ...] [ORDER BY ...] [LIMIT ...] [OFFSET ...]
    final selectMatch = RegExp(
      r'^\s*SELECT\s+(.*?)\s+FROM\s+["`]?([a-zA-Z0-9_]+)["`]?(?:\s+[a-zA-Z0-9_]+)?(?:\s+WHERE\s+(.*?))?(?:\s+ORDER\s+BY\s+.*?)?(?:\s+LIMIT\s+(\d+|\$\d+|@\w+))?(?:\s+OFFSET\s+(\d+|\$\d+|@\w+))?$',
      caseSensitive: false,
      dotAll: true,
    ).firstMatch(trimmed);

    if (selectMatch != null) {
      final selectCols = selectMatch.group(1)!.trim().toUpperCase();
      // Skip unsupported aggregate functions
      if (!selectCols.contains('SUM(') && !selectCols.contains('AVG(') && !selectCols.contains('MAX(') && !selectCols.contains('MIN(')) {
        final table = selectMatch.group(2)!;
        final whereClause = selectMatch.group(3);
        final limitStr = selectMatch.group(4);
        final offsetStr = selectMatch.group(5);

        int? limit;
        if (limitStr != null) {
          limit = _resolveNumber(limitStr, substitutionValues: substitutionValues, parameters: parameters);
        }
        int? offset;
        if (offsetStr != null) {
          offset = _resolveNumber(offsetStr, substitutionValues: substitutionValues, parameters: parameters);
        }

        final filters = _extractWhereFilters(whereClause, substitutionValues: substitutionValues, parameters: parameters);
        return await crudGet(table, queryParams: filters, limit: limit, offset: offset);
      }
    }

    // 3. INSERT INTO <table> (...) VALUES (...)
    final insertMatch = RegExp(
      r'^\s*INSERT\s+INTO\s+["`]?([a-zA-Z0-9_]+)["`]?\s*\((.*?)\)\s*VALUES\s*\((.*?)\)',
      caseSensitive: false,
      dotAll: true,
    ).firstMatch(trimmed);

    if (insertMatch != null) {
      final table = insertMatch.group(1)!;
      final colsStr = insertMatch.group(2)!;
      final valsStr = insertMatch.group(3)!;

      final cols = _splitRespectingQuotes(colsStr).map((c) => c.trim().replaceAll(RegExp(r'["`]'), '')).toList();
      final valTokens = _splitRespectingQuotes(valsStr).map((v) => v.trim()).toList();

      if (cols.length == valTokens.length) {
        final Map<String, dynamic> body = {};
        for (int i = 0; i < cols.length; i++) {
          final col = cols[i];
          final tok = valTokens[i];
          final val = _resolveValue(tok, substitutionValues: substitutionValues, parameters: parameters);
          if (val != null) body[col] = val;
        }
        return await crudCreate(table, body);
      }
    }

    // 4. DELETE FROM <table> WHERE ...
    final deleteMatch = RegExp(
      r'^\s*DELETE\s+FROM\s+["`]?([a-zA-Z0-9_]+)["`]?(?:\s+[a-zA-Z0-9_]+)?(?:\s+WHERE\s+(.*?))?$',
      caseSensitive: false,
      dotAll: true,
    ).firstMatch(trimmed);

    if (deleteMatch != null) {
      final table = deleteMatch.group(1)!;
      final whereClause = deleteMatch.group(2);
      final filters = _extractWhereFilters(whereClause, substitutionValues: substitutionValues, parameters: parameters);
      await crudDeleteWhere(table, filters);
      return Result([]);
    }

    // 5. UPDATE <table> SET ... [WHERE ...]
    final updateMatch = RegExp(
      r'^\s*UPDATE\s+["`]?([a-zA-Z0-9_]+)["`]?(?:\s+[a-zA-Z0-9_]+)?\s+SET\s+(.*?)(?:\s+WHERE\s+(.*?))?$',
      caseSensitive: false,
      dotAll: true,
    ).firstMatch(trimmed);

    if (updateMatch != null) {
      final table = updateMatch.group(1)!;
      final setClause = updateMatch.group(2)!;
      final whereClause = updateMatch.group(3);

      final assignments = _splitRespectingQuotes(setClause);
      final Map<String, dynamic> updateData = {};
      for (final a in assignments) {
        final eqIdx = a.indexOf('=');
        if (eqIdx > 0) {
          final col = a.substring(0, eqIdx).trim().replaceAll(RegExp(r'["`]'), '');
          final rawVal = a.substring(eqIdx + 1).trim();
          final resolved = _resolveValue(rawVal, substitutionValues: substitutionValues, parameters: parameters);
          if (resolved != null) {
            updateData[col] = resolved;
          }
        }
      }

      final filters = _extractWhereFilters(whereClause, substitutionValues: substitutionValues, parameters: parameters);
      final id = filters['id'] ?? filters['user_id'] ?? filters['temple_uid'] ?? filters['review_id'] ?? filters['org_id'];
      if (id != null) {
        return await crudUpdate(table, id, updateData);
      }
      return Result([]);
    }

    return null;
  }

  // ── Fallback transport ─────────────────────────────────

  Future<Map<String, dynamic>> _wsQuery(String sql, {Map<String, dynamic>? substitutionValues, List<dynamic>? parameters}) {
    return RealtimeCommunicationService.to.pushRequest('learning:lobby', 'query', {
      'sql': sql,
      if (substitutionValues != null) 'substitution_values': substitutionValues,
      if (parameters != null) 'parameters': parameters,
    });
  }

  Future<Map<String, dynamic>> _restQuery(String sql, {Map<String, dynamic>? substitutionValues, List<dynamic>? parameters}) async {
    final uri = Uri.parse('$_baseUrl/api/v1/query');
    final response = await http
        .post(uri, headers: {'Content-Type': 'application/json', 'x-client': 'dharma-kendra-mobile'}, body: jsonEncode({
          'sql': sql,
          if (substitutionValues != null) 'substitution_values': substitutionValues,
          if (parameters != null) 'parameters': parameters,
        }))
        .timeout(const Duration(seconds: 10));
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    }
    throw Exception('HTTP ${response.statusCode}: ${response.body}');
  }

  Future<Map<String, dynamic>> _query(String sql, {Map<String, dynamic>? substitutionValues, List<dynamic>? parameters}) {
    if (_useWebSocket) return _wsQuery(sql, substitutionValues: substitutionValues, parameters: parameters);
    return _restQuery(sql, substitutionValues: substitutionValues, parameters: parameters);
  }

  Future<Result> query(
    String sql, {
    Map<String, dynamic>? substitutionValues,
  }) async {
    lastError = null;
    try {
      final crudResult = await _tryExecuteAsCrud(sql, substitutionValues: substitutionValues);
      if (crudResult != null) {
        return crudResult;
      }
      final data = await _query(sql, substitutionValues: substitutionValues);
      return Result(_parseRows(data));
    } catch (e) {
      lastError = e.toString();
      Get.log('DatabaseService Query Error: $e');
      return Result([]);
    }
  }

  Future<Result> queryIndexed(
    String sql, {
    List<dynamic>? parameters,
  }) async {
    lastError = null;
    try {
      final crudResult = await _tryExecuteAsCrud(sql, parameters: parameters);
      if (crudResult != null) {
        return crudResult;
      }
      final data = await _query(sql, parameters: parameters);
      return Result(_parseRows(data));
    } catch (e) {
      lastError = e.toString();
      Get.log('DatabaseService QueryIndexed Error: $e');
      return Result([]);
    }
  }

  Future<void> close() async {}
}

class Result extends Iterable<DbRow> {
  final List<DbRow> _rows;
  Result(this._rows);

  @override
  Iterator<DbRow> get iterator => _rows.iterator;

  @override
  bool get isEmpty => _rows.isEmpty;

  @override
  bool get isNotEmpty => _rows.isNotEmpty;

  @override
  DbRow get first => _rows.first;

  @override
  int get length => _rows.length;
}

class DbRow {
  final List<dynamic> _values;
  final Map<String, dynamic> _columnMap;

  DbRow(this._values, this._columnMap);

  dynamic operator [](Object index) {
    if (index is int) {
      if (index >= 0 && index < _values.length) return _values[index];
      return null;
    }
    if (index is String) {
      return _columnMap[index];
    }
    return null;
  }

  Map<String, dynamic> toColumnMap() => _columnMap;
}
