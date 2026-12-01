import 'dart:convert';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import 'realtime_communication_service.dart';
import 'secure_config.dart';
import '../models/learning/learning_models.dart';

class LearningApiService extends GetxService {
  static LearningApiService get to => Get.find();

  Future<LearningApiService> init() async {
    return this;
  }

  bool get _useWebSocket =>
      SecureConfig.get('USE_WEBSOCKET', fallback: 'true') == 'true';

  String get _baseUrl => SecureConfig.getRequired('API_BASE_URL');

  // ── Transport helpers ──────────────────────────────────

  Future<List<Map<String, dynamic>>> _getCachedOrFetchList({
    required String cacheKey,
    required String table,
    required Future<Map<String, dynamic>> Function() fetchFunction,
  }) async {
    final storage = GetStorage();
    List<dynamic>? cachedList = storage.read<List>(cacheKey);

    final rcs = Get.find<RealtimeCommunicationService>();
    if (rcs.socketConnected.value) {
      try {
        final serverCount = await getRecordCount(table);
        if (cachedList != null && cachedList.length == serverCount) {
          return cachedList.map((e) => Map<String, dynamic>.from(e)).toList();
        }
      } catch (_) {}
    } else {
      if (cachedList != null) {
        return cachedList.map((e) => Map<String, dynamic>.from(e)).toList();
      }
    }

    final res = await fetchFunction();
    final rows = _mapCrudResponse(res);
    storage.write(cacheKey, rows);
    return rows;
  }

  Future<List<Map<String, dynamic>>> _getCachedOrFetchDetailList({
    required String cacheKey,
    required Future<Map<String, dynamic>> Function() fetchFunction,
  }) async {
    final storage = GetStorage();
    List<dynamic>? cachedList = storage.read<List>(cacheKey);

    final rcs = Get.find<RealtimeCommunicationService>();
    if (!rcs.socketConnected.value && cachedList != null) {
      return cachedList.map((e) => Map<String, dynamic>.from(e)).toList();
    }

    try {
      final res = await fetchFunction();
      final rows = _mapCrudResponse(res);
      storage.write(cacheKey, rows);
      return rows;
    } catch (e) {
      if (cachedList != null) {
        return cachedList.map((e) => Map<String, dynamic>.from(e)).toList();
      }
      rethrow;
    }
  }


  Future<Map<String, dynamic>> _wsCall(
      String event, Map<String, dynamic> payload) {
    return Get.find<RealtimeCommunicationService>()
        .pushRequest('learning:lobby', event, payload);
  }

  Future<Map<String, dynamic>> _restCrudGet(String table,
      {Map<String, String>? filters, int? limit, int? offset}) async {
    var uri = Uri.parse('$_baseUrl/api/v1/crud/$table');
    final params = <String, String>{};
    if (filters != null) params.addAll(filters);
    if (limit != null) params['limit'] = limit.toString();
    if (offset != null) params['offset'] = offset.toString();
    if (params.isNotEmpty) uri = uri.replace(queryParameters: params);

    final response = await http.get(uri, headers: {
      'x-client': 'dharma-kendra-mobile'
    }).timeout(const Duration(seconds: 10));
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    }
    throw Exception('HTTP ${response.statusCode}: ${response.body}');
  }

  Future<Map<String, dynamic>> _restCrudGetSingle(
      String table, String id) async {
    final uri = Uri.parse('$_baseUrl/api/v1/crud/$table/$id');
    final response = await http.get(uri, headers: {
      'x-client': 'dharma-kendra-mobile'
    }).timeout(const Duration(seconds: 10));
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final body = jsonDecode(response.body);
      return _mapCrudSingle(body);
    }
    throw Exception('HTTP ${response.statusCode}: ${response.body}');
  }


  // ── Response helpers ───────────────────────────────────

  List<Map<String, dynamic>> _mapCrudResponse(Map<String, dynamic> data) {
    if (data['columns'] == null || data['rows'] == null) return [];
    final List<String> columns = (data['columns'] as List).cast<String>();
    final List<dynamic> rows = data['rows'] as List;
    return rows.map((row) {
      final List<dynamic> values = row as List;
      final Map<String, dynamic> map = {};
      for (int i = 0; i < columns.length; i++) {
        map[columns[i]] = values[i];
      }
      return map;
    }).toList();
  }

  Map<String, dynamic> _mapCrudSingle(Map<String, dynamic> data) {
    final list = _mapCrudResponse(data);
    if (list.isEmpty) throw Exception('Item not found');
    return list.first;
  }

  // ── Record Count ───────────────────────────────────────

  Future<int> getRecordCount(String table,
      {Map<String, String>? queryParams}) async {
    if (_useWebSocket) {
      final res = await _wsCall('get_record_count',
          {'table': table, 'query_params': queryParams ?? {}});
      return res['count'] as int? ?? 0;
    }
    final uri = Uri.parse('$_baseUrl/api/v1/crud/$table/count')
        .replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: {
      'x-client': 'dharma-kendra-mobile'
    }).timeout(const Duration(seconds: 10));
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final body = jsonDecode(response.body);
      return body['count'] as int? ?? 0;
    }
    return 0;
  }

  // ── Scriptures ──

  Future<List<Scripture>> getScriptures({String? category}) async {
    List<Map<String, dynamic>> items;
    if (category == null) {
      items = await _getCachedOrFetchList(
        cacheKey: 'cached_learning_scriptures',
        table: 'learning_scriptures',
        fetchFunction: () => _useWebSocket
            ? _wsCall('get_scriptures', {})
            : _restCrudGet('learning_scriptures', limit: 100),
      );
    } else {
      if (_useWebSocket) {
        final payload = <String, dynamic>{};
        payload['category'] = category;
        final res = await _wsCall('get_scriptures', payload);
        items = _mapCrudResponse(res);
      } else {
        final filters = {'category': category};
        final res = await _restCrudGet('learning_scriptures',
            filters: filters, limit: 100);
        items = _mapCrudResponse(res);
      }
    }
    return items.map((j) => _scriptureFromJson(j)).toList();
  }

  Future<Scripture> getScripture(String id) async {
    Map<String, dynamic> item;
    if (_useWebSocket) {
      final res = await _wsCall('get_scripture', {'id': id});
      item = _mapCrudSingle(res);
    } else {
      item = await _restCrudGetSingle('learning_scriptures', id);
    }
    return _scriptureFromJson(item);
  }

  Future<List<ScriptureChapter>> getChapters(String scriptureId) async {
    final items = await _getCachedOrFetchDetailList(
      cacheKey: 'cached_chapters_$scriptureId',
      fetchFunction: () => _useWebSocket
          ? _wsCall('get_chapters', {'scripture_id': scriptureId})
          : _restCrudGet('learning_scripture_chapters', filters: {'scripture_id': scriptureId}),
    );
    items.sort((a, b) =>
        (a['number'] as int? ?? 0).compareTo(b['number'] as int? ?? 0));
    return items.map((j) => _chapterFromJson(j)).toList();
  }

  Future<List<Verse>> getVerses(String chapterId,
      {int page = 1, int limit = 20}) async {
    final items = await _getCachedOrFetchDetailList(
      cacheKey: 'cached_verses_${chapterId}_${page}_$limit',
      fetchFunction: () => _useWebSocket
          ? _wsCall('get_verses', {
              'chapter_id': chapterId,
              'limit': limit,
              'offset': (page - 1) * limit
            })
          : _restCrudGet('learning_verses',
              filters: {'chapter_id': chapterId},
              limit: limit,
              offset: (page - 1) * limit),
    );
    items.sort((a, b) =>
        (a['sort_order'] as int? ?? 0).compareTo(b['sort_order'] as int? ?? 0));
    return items.map((j) => _verseFromJson(j)).toList();
  }

  Future<Verse> getVerse(String id) async {
    Map<String, dynamic> item;
    if (_useWebSocket) {
      final res = await _wsCall('get_verse', {'id': id});
      item = _mapCrudSingle(res);
    } else {
      item = await _restCrudGetSingle('learning_verses', id);
    }
    return _verseFromJson(item);
  }

  Future<List<Verse>> searchVerses(String query, {int limit = 20}) async {
    List<Map<String, dynamic>> items;
    if (_useWebSocket) {
      final res =
          await _wsCall('search_verses', {'query': query, 'limit': limit});
      items = _mapCrudResponse(res);
    } else {
      final res = await _restCrudGet('learning_verses', limit: limit);
      items = _mapCrudResponse(res);
    }
    return items.map((j) => _verseFromJson(j)).toList();
  }

  // ── Schools ──

  Future<List<PhilosophicalSchool>> getSchools({String? category}) async {
    List<Map<String, dynamic>> items;
    if (category == null) {
      items = await _getCachedOrFetchList(
        cacheKey: 'cached_learning_schools',
        table: 'learning_schools',
        fetchFunction: () => _useWebSocket
            ? _wsCall('get_schools', {})
            : _restCrudGet('learning_schools'),
      );
    } else {
      if (_useWebSocket) {
        final payload = <String, dynamic>{'category': category};
        final res = await _wsCall('get_schools', payload);
        items = _mapCrudResponse(res);
      } else {
        final filters = {'category': category};
        final res = await _restCrudGet('learning_schools', filters: filters);
        items = _mapCrudResponse(res);
      }
    }
    return items.map((j) => _schoolFromJson(j)).toList();
  }

  Future<PhilosophicalSchool> getSchool(String id) async {
    Map<String, dynamic> item;
    if (_useWebSocket) {
      final res = await _wsCall('get_school', {'id': id});
      item = _mapCrudSingle(res);
    } else {
      item = await _restCrudGetSingle('learning_schools', id);
    }
    return _schoolFromJson(item);
  }

  // ── Stotrams ──

  Future<List<Stotram>> getStotrams({String? deity, String? tradition}) async {
    List<Map<String, dynamic>> items;
    if (deity == null && tradition == null) {
      items = await _getCachedOrFetchList(
        cacheKey: 'cached_learning_stotrams',
        table: 'learning_stotrams',
        fetchFunction: () => _useWebSocket
            ? _wsCall('get_stotrams', {})
            : _restCrudGet('learning_stotrams'),
      );
    } else {
      if (_useWebSocket) {
        final payload = <String, dynamic>{};
        if (deity != null) payload['deity'] = deity;
        if (tradition != null) payload['tradition'] = tradition;
        final res = await _wsCall('get_stotrams', payload);
        items = _mapCrudResponse(res);
      } else {
        final filters = <String, String>{};
        if (deity != null) filters['deity'] = deity;
        if (tradition != null) filters['tradition'] = tradition;
        final res = await _restCrudGet('learning_stotrams',
            filters: filters.isNotEmpty ? filters : null);
        items = _mapCrudResponse(res);
      }
    }
    return items.map((j) => _stotramFromJson(j)).toList();
  }

  Future<Stotram> getStotram(String id) async {
    Map<String, dynamic> item;
    if (_useWebSocket) {
      final res = await _wsCall('get_stotram', {'id': id});
      item = _mapCrudSingle(res);
    } else {
      item = await _restCrudGetSingle('learning_stotrams', id);
    }
    return _stotramFromJson(item);
  }

  Future<List<StotramVerse>> getStotramVerses(String stotramId) async {
    final items = await _getCachedOrFetchDetailList(
      cacheKey: 'cached_stotram_verses_$stotramId',
      fetchFunction: () => _useWebSocket
          ? _wsCall('get_stotram_verses', {'stotram_id': stotramId})
          : _restCrudGet('learning_stotram_verses', filters: {'stotram_id': stotramId}),
    );
    items.sort((a, b) => (a['verse_number'] as int? ?? 0)
        .compareTo(b['verse_number'] as int? ?? 0));
    return items.map((j) => _stotramVerseFromJson(j)).toList();
  }

  // ── Sanskrit Courses ──

  Future<List<SanskritCourse>> getSanskritCourses() async {
    final items = await _getCachedOrFetchList(
      cacheKey: 'cached_learning_courses',
      table: 'learning_courses',
      fetchFunction: () => _useWebSocket
          ? _wsCall('get_sanskrit_courses', {})
          : _restCrudGet('learning_sanskrit_courses'),
    );
    return items.map((j) => _sanskritCourseFromJson(j)).toList();
  }

  Future<SanskritCourse> getSanskritCourse(String id) async {
    Map<String, dynamic> item;
    if (_useWebSocket) {
      final res = await _wsCall('get_sanskrit_course', {'id': id});
      item = _mapCrudSingle(res);
    } else {
      item = await _restCrudGetSingle('learning_sanskrit_courses', id);
    }
    return _sanskritCourseFromJson(item);
  }

  Future<List<SanskritLesson>> getLessons(String courseId) async {
    final items = await _getCachedOrFetchDetailList(
      cacheKey: 'cached_lessons_$courseId',
      fetchFunction: () => _useWebSocket
          ? _wsCall('get_sanskrit_lessons', {'course_id': courseId})
          : _restCrudGet('learning_sanskrit_lessons', filters: {'course_id': courseId}),
    );
    items.sort(
        (a, b) => (a['order'] as int? ?? 0).compareTo(b['order'] as int? ?? 0));
    return items.map((j) => _sanskritLessonFromJson(j)).toList();
  }

  Future<SanskritLesson> getLesson(String id) async {
    Map<String, dynamic> item;
    if (_useWebSocket) {
      final res = await _wsCall('get_sanskrit_lesson', {'id': id});
      item = _mapCrudSingle(res);
    } else {
      item = await _restCrudGetSingle('learning_sanskrit_lessons', id);
    }
    return _sanskritLessonFromJson(item);
  }

  Future<List<SanskritExercise>> getExercises(String lessonId) async {
    final items = await _getCachedOrFetchDetailList(
      cacheKey: 'cached_exercises_$lessonId',
      fetchFunction: () => _useWebSocket
          ? _wsCall('get_sanskrit_exercises', {'lesson_id': lessonId})
          : _restCrudGet('learning_sanskrit_exercises', filters: {'lesson_id': lessonId}),
    );
    return items.map((j) => _exerciseFromJson(j)).toList();
  }

  Future<bool> submitExerciseResult(
      String exerciseId, String answer, String userId) async {
    if (_useWebSocket) {
      await _wsCall('submit_exercise_result',
          {'exercise_id': exerciseId, 'answer': answer, 'user_id': userId});
    } else {
      await http.post(
        Uri.parse('$_baseUrl/api/v1/learning/exercise/submit'),
        headers: {
          'Content-Type': 'application/json',
          'x-client': 'dharma-kendra-mobile'
        },
        body: jsonEncode(
            {'exercise_id': exerciseId, 'answer': answer, 'user_id': userId}),
      );
    }
    return true;
  }

  // ── Quizzes ──

  Future<List<Quiz>> getQuizzes({String? scriptureId}) async {
    List<Map<String, dynamic>> items;
    if (scriptureId == null) {
      items = await _getCachedOrFetchList(
        cacheKey: 'cached_learning_quizzes',
        table: 'learning_quizzes',
        fetchFunction: () => _useWebSocket
            ? _wsCall('get_quizzes', {})
            : _restCrudGet('learning_quizzes'),
      );
    } else {
      if (_useWebSocket) {
        final payload = <String, dynamic>{'source_scripture_id': scriptureId};
        final res = await _wsCall('get_quizzes', payload);
        items = _mapCrudResponse(res);
      } else {
        final filters = {'source_scripture_id': scriptureId};
        final res = await _restCrudGet('learning_quizzes', filters: filters);
        items = _mapCrudResponse(res);
      }
    }
    return items.map((j) => _quizFromJson(j)).toList();
  }

  Future<Quiz> getQuiz(String id) async {
    Map<String, dynamic> item;
    if (_useWebSocket) {
      final res = await _wsCall('get_quiz', {'id': id});
      item = _mapCrudSingle(res);
    } else {
      item = await _restCrudGetSingle('learning_quizzes', id);
    }
    return _quizFromJson(item);
  }

  Future<List<QuizQuestion>> getQuizQuestions(String quizId) async {
    final items = await _getCachedOrFetchDetailList(
      cacheKey: 'cached_quiz_questions_$quizId',
      fetchFunction: () => _useWebSocket
          ? _wsCall('get_quiz_questions', {'quiz_id': quizId})
          : _restCrudGet('learning_quiz_questions', filters: {'quiz_id': quizId}),
    );
    return items.map((j) => _quizQuestionFromJson(j)).toList();
  }

  Future<QuizAttempt> submitQuizAttempt(
      String quizId, String userId, List<AnswerRecord> answers) async {
    final score = answers.where((a) => a.correct).length;
    final total = answers.length;
    final payload = {
      'quiz_id': quizId,
      'user_id': userId,
      'score': score,
      'total_possible': total,
      'percentage': total > 0 ? (score / total) * 100 : 0,
      'time_taken_sec': 0,
      'completed_at': DateTime.now().toIso8601String(),
    };
    Map<String, dynamic> item;
    if (_useWebSocket) {
      final res = await _wsCall('submit_quiz_attempt', payload);
      item = _mapCrudSingle(res);
    } else {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/v1/crud/learning_quiz_attempts'),
        headers: {
          'Content-Type': 'application/json',
          'x-client': 'dharma-kendra-mobile'
        },
        body: jsonEncode({
          'quiz_id': quizId,
          'user_id': userId,
          'score': score,
          'total_possible': total,
          'percentage': payload['percentage'],
          'time_taken_sec': 0,
          'completed_at': payload['completed_at'],
        }),
      );
      if (response.statusCode >= 200 && response.statusCode < 300) {
        item = _mapCrudSingle(jsonDecode(response.body));
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    }
    return _quizAttemptFromJson(item);
  }

  Future<List<QuizAttempt>> getQuizAttempts(
      String quizId, String userId) async {
    List<Map<String, dynamic>> items;
    if (_useWebSocket) {
      final res = await _wsCall(
          'get_quiz_attempts', {'quiz_id': quizId, 'user_id': userId});
      items = _mapCrudResponse(res);
    } else {
      final res = await _restCrudGet('learning_quiz_attempts',
          filters: {'quiz_id': quizId, 'user_id': userId});
      items = _mapCrudResponse(res);
    }
    return items.map((j) => _quizAttemptFromJson(j)).toList();
  }

  // ── Flashcards ──

  Future<List<FlashcardDeck>> getFlashcardDecks() async {
    final items = await _getCachedOrFetchList(
      cacheKey: 'cached_learning_flashcard_decks',
      table: 'learning_flashcard_decks',
      fetchFunction: () => _useWebSocket
          ? _wsCall('get_flashcard_decs', {})
          : _restCrudGet('learning_flashcard_decks'),
    );
    return items.map((j) => _flashcardDeckFromJson(j)).toList();
  }

  Future<FlashcardDeck> getFlashcardDeck(String id) async {
    Map<String, dynamic> item;
    if (_useWebSocket) {
      final res = await _wsCall('get_flashcard_deck', {'id': id});
      item = _mapCrudSingle(res);
    } else {
      item = await _restCrudGetSingle('learning_flashcard_decks', id);
    }
    return _flashcardDeckFromJson(item);
  }

  Future<List<Flashcard>> getFlashcards(String deckId, {int limit = 50}) async {
    final items = await _getCachedOrFetchDetailList(
      cacheKey: 'cached_flashcards_${deckId}_$limit',
      fetchFunction: () => _useWebSocket
          ? _wsCall('get_flashcards', {'deck_id': deckId, 'limit': limit})
          : _restCrudGet('learning_flashcards',
              filters: {'deck_id': deckId}, limit: limit),
    );
    return items.map((j) => _flashcardFromJson(j)).toList();
  }

  Future<bool> submitFlashcardReview(
      String flashcardId, String userId, int rating) async {
    if (_useWebSocket) {
      await _wsCall('submit_flashcard_review', {
        'flashcard_id': flashcardId,
        'user_id': userId,
        'last_rating': rating,
        'total_reviews': 1,
      });
    } else {
      await http.post(
        Uri.parse('$_baseUrl/api/v1/crud/learning_flashcard_reviews'),
        headers: {
          'Content-Type': 'application/json',
          'x-client': 'dharma-kendra-mobile'
        },
        body: jsonEncode({
          'flashcard_id': flashcardId,
          'user_id': userId,
          'last_rating': rating,
          'total_reviews': 1,
        }),
      );
    }
    return true;
  }

  Future<Map<String, int>> getReviewStats(String userId) async {
    List<Map<String, dynamic>> items;
    if (_useWebSocket) {
      final res = await _wsCall('get_review_stats', {'user_id': userId});
      items = _mapCrudResponse(res);
    } else {
      final res = await _restCrudGet('learning_flashcard_reviews', filters: {'user_id': userId});
      items = _mapCrudResponse(res);
    }
    return {
      'total_reviewed': items.length,
      'mastered':
          items.where((i) => (i['last_rating'] as int? ?? 0) >= 4).length,
    };
  }

  // ── Videos ──

  Future<List<VideoTutorial>> getVideoTutorials(
      {String? scriptureId, String? lessonId}) async {
    List<Map<String, dynamic>> items;
    if (scriptureId == null && lessonId == null) {
      items = await _getCachedOrFetchList(
        cacheKey: 'cached_learning_video_tutorials',
        table: 'learning_video_tutorials',
        fetchFunction: () => _useWebSocket
            ? _wsCall('get_video_tutorials', {})
            : _restCrudGet('learning_video_tutorials'),
      );
    } else {
      if (_useWebSocket) {
        final payload = <String, dynamic>{};
        if (scriptureId != null)
          payload['associated_scripture_id'] = scriptureId;
        if (lessonId != null) payload['associated_lesson_id'] = lessonId;
        final res = await _wsCall('get_video_tutorials', payload);
        items = _mapCrudResponse(res);
      } else {
        final filters = <String, String>{};
        if (scriptureId != null)
          filters['associated_scripture_id'] = scriptureId;
        if (lessonId != null) filters['associated_lesson_id'] = lessonId;
        final res = await _restCrudGet('learning_video_tutorials',
            filters: filters.isNotEmpty ? filters : null);
        items = _mapCrudResponse(res);
      }
    }
    return items.map((j) => _videoFromJson(j)).toList();
  }

  Future<bool> updateVideoProgress(
      String videoId, String userId, int position, bool completed) async {
    if (_useWebSocket) {
      await _wsCall('update_video_progress', {
        'video_id': videoId,
        'user_id': userId,
        'last_position_sec': position,
        'completed': completed,
      });
    } else {
      await http.post(
        Uri.parse('$_baseUrl/api/v1/crud/learning_video_progress'),
        headers: {
          'Content-Type': 'application/json',
          'x-client': 'dharma-kendra-mobile'
        },
        body: jsonEncode({
          'video_id': videoId,
          'user_id': userId,
          'last_position_sec': position,
          'completed': completed,
        }),
      );
    }
    return true;
  }

  // ── Glossary ──

  Future<List<GlossaryWord>> searchGlossary(String query,
      {int limit = 30}) async {
    List<Map<String, dynamic>> items;
    if (_useWebSocket) {
      final res =
          await _wsCall('search_glossary', {'query': query, 'limit': limit});
      items = _mapCrudResponse(res);
    } else {
      final res = await _restCrudGet('learning_glossary', limit: limit);
      items = _mapCrudResponse(res);
    }
    return items.map((j) => _glossaryFromJson(j)).toList();
  }

  Future<GlossaryWord> getGlossaryWord(String id) async {
    Map<String, dynamic> item;
    if (_useWebSocket) {
      final res = await _wsCall('get_glossary_word', {'id': id});
      item = _mapCrudSingle(res);
    } else {
      item = await _restCrudGetSingle('learning_glossary', id);
    }
    return _glossaryFromJson(item);
  }

  Future<List<GlossaryWord>> getGlossaryWords(
      {int page = 1, int limit = 30}) async {
    List<Map<String, dynamic>> items;
    if (_useWebSocket) {
      final res = await _wsCall(
          'get_glossary_words', {'limit': limit, 'offset': (page - 1) * limit});
      items = _mapCrudResponse(res);
    } else {
      final res = await _restCrudGet('learning_glossary',
          limit: limit, offset: (page - 1) * limit);
      items = _mapCrudResponse(res);
    }
    return items.map((j) => _glossaryFromJson(j)).toList();
  }

  // ── User Progress ──

  Future<StudentIdentity> getUserProgress(String userId) async {
    try {
      Map<String, dynamic> res;
      if (_useWebSocket) {
        res = await _wsCall('get_user_progress', {'user_id': userId});
      } else {
        final response = await http.get(
          Uri.parse('$_baseUrl/api/v1/learning/progress/$userId'),
          headers: {'x-client': 'dharma-kendra-mobile'},
        ).timeout(const Duration(seconds: 10));
        if (response.statusCode >= 200 && response.statusCode < 300) {
          res = jsonDecode(response.body);
        } else {
          res = {};
        }
      }
      if (res.isEmpty) {
        return StudentIdentity(
          userId: userId,
          currentLevel: 'Seeker',
          totalLessonsCompleted: 0,
          programsCompleted: 0,
          streakDays: 0,
          totalXp: 0,
          currentInterests: [],
        );
      }
      return StudentIdentity(
        userId: userId,
        currentLevel: res['current_level']?.toString() ?? 'Seeker',
        totalLessonsCompleted: res['total_lessons_completed'] as int? ?? 0,
        programsCompleted: res['programs_completed'] as int? ?? 0,
        streakDays: res['streak_days'] as int? ?? 0,
        totalXp: res['total_xp'] as int? ?? 0,
        currentInterests: [],
      );
    } catch (_) {
      return StudentIdentity(
        userId: userId,
        currentLevel: 'Seeker',
        totalLessonsCompleted: 0,
        programsCompleted: 0,
        streakDays: 0,
        totalXp: 0,
        currentInterests: [],
      );
    }
  }

  Future<Map<String, dynamic>> getUserChallenges(String userId) async {
    try {
      if (_useWebSocket) {
        return await _wsCall('get_user_challenges', {'user_id': userId});
      }
      final response = await http.get(
        Uri.parse('$_baseUrl/api/v1/learning/challenges/$userId'),
        headers: {'x-client': 'dharma-kendra-mobile'},
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body);
      }
    } catch (_) {}
    return {'goals_completed': 0, 'total_goals': 3, 'challenges': []};
  }

  Future<bool> submitLessonCompletion(
      String lessonId, int xpReward, String userId) async {
    if (_useWebSocket) {
      await _wsCall('submit_lesson_completion',
          {'user_id': userId, 'lesson_id': lessonId, 'xp_reward': xpReward});
    } else {
      await http.post(
        Uri.parse('$_baseUrl/api/v1/learning/progress/$userId'),
        headers: {
          'Content-Type': 'application/json',
          'x-client': 'dharma-kendra-mobile'
        },
        body: jsonEncode({'lesson_id': lessonId, 'xp_reward': xpReward}),
      );
    }
    return true;
  }

  Future<Map<String, dynamic>> onboardUser({
    required String name,
    required String email,
    required List<String> selectedPaths,
  }) async {
    final payload = {
      'name': name,
      'email': email,
      'selected_paths': selectedPaths
    };
    if (_useWebSocket) {
      return await _wsCall('onboard_user', payload);
    }
    final response = await http
        .post(
          Uri.parse('$_baseUrl/api/v1/learning/onboard'),
          headers: {
            'Content-Type': 'application/json',
            'x-client': 'dharma-kendra-mobile'
          },
          body: jsonEncode(payload),
        )
        .timeout(const Duration(seconds: 10));
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    }
    throw Exception('HTTP ${response.statusCode}: ${response.body}');
  }

  Future<List<LearningActivity>> getUserActivity(String userId,
      {int limit = 10}) async {
    final activities = <LearningActivity>[];

    try {
      List<Map<String, dynamic>> sadhanaItems;
      if (_useWebSocket) {
        final res = await _wsCall('get_sadhana_logs', {});
        sadhanaItems = _mapCrudResponse(res);
      } else {
        final res = await _restCrudGet('dharma_sadhana_logs',
            filters: {'user_id': userId});
        sadhanaItems = _mapCrudResponse(res);
      }
      activities.addAll(sadhanaItems.map((j) => LearningActivity(
            type: 'sadhana',
            title: j['activity_name']?.toString() ?? 'Sadhana Completed',
            timestamp: j['created_at'] != null
                ? DateTime.parse(j['created_at'].toString())
                : DateTime.now(),
            metadata:
                j['metadata'] is Map<String, dynamic> ? j['metadata'] : {},
          )));
    } catch (_) {}

    try {
      List<Map<String, dynamic>> eventItems;
      if (_useWebSocket) {
        final res = await _wsCall('get_event_attendance', {});
        eventItems = _mapCrudResponse(res);
      } else {
        final res = await _restCrudGet('event_attendances',
            filters: {'user_id': userId});
        eventItems = _mapCrudResponse(res);
      }
      activities.addAll(eventItems.map((j) => LearningActivity(
            type: 'event',
            title: 'Attended Event #${j['event_id'] ?? ''}',
            timestamp: j['created_at'] != null
                ? DateTime.parse(j['created_at'].toString())
                : DateTime.now(),
            metadata: {},
          )));
    } catch (_) {}

    try {
      List<Map<String, dynamic>> quizItems;
      if (_useWebSocket) {
        final res = await _wsCall('get_quiz_attempts_all', {});
        quizItems = _mapCrudResponse(res);
      } else {
        final res = await _restCrudGet('learning_quiz_attempts',
            filters: {'user_id': userId});
        quizItems = _mapCrudResponse(res);
      }
      activities.addAll(quizItems.map((j) => LearningActivity(
            type: 'quiz',
            title: 'Quiz Attempt: ${j['score']}/${j['total_possible']}',
            timestamp: j['completed_at'] != null
                ? DateTime.parse(j['completed_at'].toString())
                : DateTime.now(),
            metadata: {'score': j['score'], 'percentage': j['percentage']},
          )));
    } catch (_) {}

    activities.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return activities.take(limit).toList();
  }

  // ── JSON parsing ──

  Scripture _scriptureFromJson(Map<String, dynamic> j) => Scripture(
        id: j['id']?.toString() ?? '',
        title: j['title']?.toString() ?? '',
        titleSanskrit: j['title_sanskrit']?.toString(),
        category: j['category']?.toString() ?? '',
        parentScriptureId: j['parent_scripture_id']?.toString(),
        tradition: (j['tradition'] is List)
            ? (j['tradition'] as List).cast<String>()
            : [],
        totalChapters: j['total_chapters'] as int?,
        totalVerses: j['total_verses'] as int?,
        language: j['language']?.toString() ?? 'sanskrit',
        description: j['description']?.toString(),
        metadata: j['metadata'] is Map<String, dynamic> ? j['metadata'] : null,
        createdAt: j['created_at'] != null
            ? DateTime.tryParse(j['created_at'].toString())
            : null,
      );

  ScriptureChapter _chapterFromJson(Map<String, dynamic> j) => ScriptureChapter(
        id: j['id']?.toString() ?? '',
        scriptureId: j['scripture_id']?.toString() ?? '',
        number: j['number'] as int? ?? 0,
        title: j['title']?.toString(),
        titleSanskrit: j['title_sanskrit']?.toString(),
        description: j['description']?.toString(),
        verseCount: j['verse_count'] as int?,
        metadata: j['metadata'] is Map<String, dynamic> ? j['metadata'] : null,
        createdAt: j['created_at'] != null
            ? DateTime.tryParse(j['created_at'].toString())
            : null,
      );

  Verse _verseFromJson(Map<String, dynamic> j) {
    final wbw = j['word_by_word'];
    return Verse(
      id: j['id']?.toString() ?? '',
      chapterId: j['chapter_id']?.toString(),
      verseNumber: j['verse_number']?.toString() ?? '',
      scriptureId: j['scripture_id']?.toString() ?? '',
      textSanskrit: j['text_sanskrit']?.toString(),
      textIast: j['text_iast']?.toString(),
      textTransliteration: j['text_transliteration']?.toString(),
      wordByWord: wbw is List
          ? wbw.map((w) => WordBreakdown.fromJson(w)).toList()
          : null,
      translationHindi: j['translation_hindi']?.toString(),
      translationEnglish: j['translation_english']?.toString(),
      translationTelugu: j['translation_telugu']?.toString(),
      translationTamil: j['translation_tamil']?.toString(),
      translationKannada: j['translation_kannada']?.toString(),
      translationOdia: j['translation_odia']?.toString(),
      notes: j['notes']?.toString(),
      audioUrl: j['audio_url']?.toString(),
      audioDurationSec: j['audio_duration_sec'] as int?,
      metadata: j['metadata'] is Map<String, dynamic> ? j['metadata'] : null,
      sortOrder: j['sort_order'] as int?,
      verseType: j['verse_type']?.toString(),
      parentVerseId: j['parent_verse_id']?.toString(),
      createdAt: j['created_at'] != null
          ? DateTime.tryParse(j['created_at'].toString())
          : null,
    );
  }

  PhilosophicalSchool _schoolFromJson(Map<String, dynamic> j) {
    final tenets = j['key_tenets'];
    return PhilosophicalSchool(
      id: j['id']?.toString() ?? '',
      nameSanskrit: j['name_sanskrit']?.toString(),
      nameEnglish: j['name_english']?.toString() ?? '',
      category: j['category']?.toString() ?? '',
      founder: j['founder']?.toString(),
      description: j['description']?.toString(),
      keyTenets: tenets is List
          ? tenets.map((t) => SchoolTenet.fromJson(t)).toList()
          : [],
      parentSchoolId: j['parent_school_id']?.toString(),
    );
  }

  Stotram _stotramFromJson(Map<String, dynamic> j) => Stotram(
        id: j['id']?.toString() ?? '',
        title: j['title']?.toString() ?? '',
        titleSanskrit: j['title_sanskrit']?.toString(),
        deity: j['deity']?.toString(),
        tradition: j['tradition']?.toString(),
        totalVerses: j['total_verses'] as int? ?? 0,
        description: j['description']?.toString(),
        fullAudioUrl: j['full_audio_url']?.toString(),
        fullAudioDurationSec: j['full_audio_duration_sec'] as int?,
        metadata: j['metadata'] is Map<String, dynamic> ? j['metadata'] : null,
      );

  StotramVerse _stotramVerseFromJson(Map<String, dynamic> j) {
    final wbw = j['word_by_word'];
    return StotramVerse(
      id: j['id']?.toString() ?? '',
      stotramId: j['stotram_id']?.toString() ?? '',
      verseNumber: j['verse_number'] as int? ?? 0,
      textSanskrit: j['text_sanskrit']?.toString(),
      textIast: j['text_iast']?.toString(),
      wordByWord: wbw is List
          ? wbw.map((w) => WordBreakdown.fromJson(w)).toList()
          : null,
      translationHindi: j['translation_hindi']?.toString(),
      meaningPhrase: j['meaning_phrase']?.toString(),
      audioUrl: j['audio_url']?.toString(),
      audioStartSec: j['audio_start_sec'] as int?,
    );
  }

  SanskritCourse _sanskritCourseFromJson(Map<String, dynamic> j) =>
      SanskritCourse(
        id: j['id']?.toString() ?? '',
        title: j['title']?.toString() ?? '',
        description: j['description']?.toString(),
        difficulty: j['difficulty'] as int?,
        category: j['category']?.toString(),
        thumbnailUrl: j['thumbnail_url']?.toString(),
        lessonCount: j['lesson_count'] as int? ?? 0,
        progress: (j['progress'] as num?)?.toDouble() ?? 0.0,
      );

  SanskritLesson _sanskritLessonFromJson(Map<String, dynamic> j) =>
      SanskritLesson(
        id: j['id']?.toString() ?? '',
        courseId: j['course_id']?.toString(),
        title: j['title']?.toString(),
        titleSanskrit: j['title_sanskrit']?.toString(),
        lessonType: j['lesson_type']?.toString() ?? '',
        order: j['order'] as int? ?? 0,
        theoryContent: j['theory_content'] is String
            ? j['theory_content']
            : (j['theory_content'] != null
                ? jsonEncode(j['theory_content'])
                : null),
        xpReward: j['xp_reward'] as int? ?? 10,
        newWordIds: (j['new_words'] is List)
            ? (j['new_words'] as List).cast<String>()
            : [],
        grammarRules: (j['grammar_rules'] is List)
            ? (j['grammar_rules'] as List).cast<String>()
            : [],
        exerciseCount: j['exercise_count'] as int? ?? 0,
      );

  SanskritExercise _exerciseFromJson(Map<String, dynamic> j) =>
      SanskritExercise(
        id: j['id']?.toString() ?? '',
        lessonId: j['lesson_id']?.toString() ?? '',
        exerciseType: j['exercise_type']?.toString() ?? '',
        prompt: j['prompt']?.toString(),
        promptSanskrit: j['prompt_sanskrit']?.toString(),
        correctAnswer: j['correct_answer']?.toString(),
        options: (j['options'] is List)
            ? (j['options'] as List)
                .map((e) => e is String
                    ? e
                    : (e['text']?.toString() ??
                        e['label']?.toString() ??
                        e['value']?.toString() ??
                        ''))
                .toList()
            : null,
        explanation: j['explanation']?.toString(),
        hint: j['hint']?.toString(),
        difficulty: j['difficulty'] as int?,
        xpReward: j['xp_reward'] as int?,
      );

  Quiz _quizFromJson(Map<String, dynamic> j) => Quiz(
        id: j['id']?.toString() ?? '',
        title: j['title']?.toString() ?? '',
        description: j['description']?.toString(),
        quizType: j['quiz_type']?.toString() ?? '',
        questionCount: j['question_count'] as int?,
        difficulty: j['difficulty'] as int?,
        timeLimitSec: j['time_limit_sec'] as int?,
        passingScorePct: j['passing_score_pct'] as int?,
        bestScore: j['best_score'] as int?,
        attemptsCount: j['attempts_count'] as int?,
      );

  QuizQuestion _quizQuestionFromJson(Map<String, dynamic> j) => QuizQuestion(
        id: j['id']?.toString() ?? '',
        quizId: j['quiz_id']?.toString() ?? '',
        questionType: j['question_type']?.toString() ?? '',
        prompt: j['prompt']?.toString() ?? '',
        promptSanskrit: j['prompt_sanskrit']?.toString(),
        correctAnswer: j['correct_answer']?.toString() ?? '',
        options: (j['options'] is List)
            ? (j['options'] as List)
                .map((e) => e is String
                    ? e
                    : (e['text']?.toString() ??
                        e['label']?.toString() ??
                        e['value']?.toString() ??
                        ''))
                .toList()
            : null,
        explanation: j['explanation']?.toString(),
        points: j['points'] as int?,
        order: j['order'] as int?,
      );

  QuizAttempt _quizAttemptFromJson(Map<String, dynamic> j) {
    final answers = j['answers'];
    return QuizAttempt(
      id: j['id']?.toString() ?? '',
      quizId: j['quiz_id']?.toString() ?? '',
      score: j['score'] as int? ?? 0,
      totalPossible: j['total_possible'] as int? ?? 0,
      percentage: (j['percentage'] as num?)?.toDouble() ?? 0.0,
      timeTakenSec: j['time_taken_sec'] as int? ?? 0,
      completedAt: j['completed_at'] != null
          ? DateTime.tryParse(j['completed_at'].toString())
          : null,
      answers: answers is List
          ? answers.map((a) => AnswerRecord.fromJson(a)).toList()
          : null,
    );
  }

  FlashcardDeck _flashcardDeckFromJson(Map<String, dynamic> j) => FlashcardDeck(
        id: j['id']?.toString() ?? '',
        title: j['title']?.toString() ?? '',
        description: j['description']?.toString(),
        sourceType: j['source_type']?.toString(),
        cardCount: j['card_count'] as int? ?? 0,
        dueCount: j['due_count'] as int? ?? 0,
      );

  Flashcard _flashcardFromJson(Map<String, dynamic> j) => Flashcard(
        id: j['id']?.toString() ?? '',
        deckId: j['deck_id']?.toString() ?? '',
        front: j['front']?.toString() ?? '',
        frontIast: j['front_iast']?.toString(),
        back: j['back']?.toString() ?? '',
        backDetail: j['back_detail']?.toString(),
        audioFront: j['audio_front']?.toString(),
        associatedVerseId: j['associated_verse_id']?.toString(),
        tags: (j['tags'] is List) ? (j['tags'] as List).cast<String>() : null,
      );

  VideoTutorial _videoFromJson(Map<String, dynamic> j) => VideoTutorial(
        id: j['id']?.toString() ?? '',
        title: j['title']?.toString() ?? '',
        titleSanskrit: j['title_sanskrit']?.toString(),
        description: j['description']?.toString(),
        instructorName: j['instructor_name']?.toString(),
        provider: j['provider']?.toString() ?? 'youtube',
        videoUrl: j['video_url']?.toString() ?? '',
        thumbnailUrl: j['thumbnail_url']?.toString(),
        durationSec: j['duration_sec'] as int?,
        language: j['language']?.toString(),
        captionsUrl: j['captions_url']?.toString(),
        transcript: j['transcript']?.toString(),
        tags: (j['tags'] is List) ? (j['tags'] as List).cast<String>() : null,
        difficulty: j['difficulty'] as int?,
        progress: j['progress'] as int? ?? 0,
        completed: j['completed'] as bool? ?? false,
      );

  GlossaryWord _glossaryFromJson(Map<String, dynamic> j) {
    final examples = j['usage_examples'];
    return GlossaryWord(
      id: j['id']?.toString() ?? '',
      wordSanskrit: j['word_sanskrit']?.toString() ?? '',
      wordIast: j['word_iast']?.toString() ?? '',
      wordPhonetic: j['word_phonetic']?.toString(),
      partOfSpeech: j['part_of_speech']?.toString(),
      gender: j['gender']?.toString(),
      root: j['root']?.toString(),
      meaningPrimary: j['meaning_primary']?.toString(),
      meaningHindi: j['meaning_hindi']?.toString(),
      meaningSecondary: (j['meaning_secondary'] is List)
          ? (j['meaning_secondary'] as List).cast<String>()
          : null,
      usageExamples: examples is List
          ? examples.map((e) => UsageExample.fromJson(e)).toList()
          : null,
      audioUrl: j['audio_url']?.toString(),
      difficultyLevel: j['difficulty_level'] as int?,
      tags: (j['tags'] is List) ? (j['tags'] as List).cast<String>() : null,
    );
  }
}
