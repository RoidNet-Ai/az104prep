import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/question.dart';

/// Loads the offline question bank from bundled JSON assets: one manifest that
/// declares the domains and their lessons, and one JSON file per lesson.
class QuestionRepository {
  QuestionRepository();

  static const String _manifestPath = 'assets/questions/manifest.json';
  static String _lessonPath(String id) => 'assets/questions/$id.json';

  /// The free tier is 35 percent of a lesson, capped at 100 questions. The cap
  /// keeps a very large lesson from giving away more than a full free set, and
  /// the percentage keeps every lesson usable without paying.
  static const double freeShare = 0.35;
  static const int freeCap = 100;

  static int freeLimit(int lessonCount) {
    if (lessonCount <= 0) return 0;
    final share = (lessonCount * freeShare).ceil();
    return share < freeCap ? share : freeCap;
  }

  Map<String, dynamic>? _manifest;
  List<Domain>? _domains;
  List<Lesson>? _lessons;
  final Map<String, List<Question>> _cache = {};
  final Random _rng = Random(42); // fixed seed: deterministic golden screenshots

  /// Lessons with fewer questions than this are hidden everywhere, so a user
  /// never opens a lesson that is nearly empty.
  static const int minQuestionsToShow = 4;

  Future<Map<String, dynamic>> _loadManifest() async {
    if (_manifest != null) return _manifest!;
    final raw = await rootBundle.loadString(_manifestPath);
    _manifest = jsonDecode(raw) as Map<String, dynamic>;
    return _manifest!;
  }

  Future<List<Domain>> domains() async {
    if (_domains != null) return _domains!;
    final json = await _loadManifest();
    final all = (json['domains'] as List<dynamic>? ?? const [])
        .map((e) => Domain.fromJson(e as Map<String, dynamic>))
        .toList();
    _domains = all;
    return all;
  }

  Future<List<Lesson>> lessons() async {
    if (_lessons != null) return _lessons!;
    final json = await _loadManifest();
    final declared = (json['lessons'] as List<dynamic>? ?? const [])
        .map((e) => Lesson.fromJson(e as Map<String, dynamic>))
        .toList();
    final shown = <Lesson>[];
    for (final lesson in declared) {
      final questions = await questionsFor(lesson.id);
      if (questions.length >= minQuestionsToShow) {
        shown.add(lesson.withCount(questions.length));
      }
    }
    _lessons = shown;
    return shown;
  }

  Future<Lesson?> lesson(String lessonId) async {
    for (final lesson in await lessons()) {
      if (lesson.id == lessonId) return lesson;
    }
    return null;
  }

  Future<List<Lesson>> lessonsOf(String domainId) async =>
      (await lessons()).where((l) => l.domainId == domainId).toList();

  /// Questions of one lesson. A missing asset means the lesson has not shipped
  /// yet and returns an empty list.
  Future<List<Question>> questionsFor(String lessonId) async {
    if (_cache.containsKey(lessonId)) return _cache[lessonId]!;
    try {
      final raw = await rootBundle.loadString(_lessonPath(lessonId));
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final list = (json['questions'] as List<dynamic>)
          .map((e) => Question.fromJson(lessonId, e as Map<String, dynamic>))
          .map((q) => q.shuffled(_rng))
          .toList();
      _cache[lessonId] = list;
      return list;
    } on Exception {
      _cache[lessonId] = const [];
      return const [];
    }
  }

  Future<List<Question>> allQuestions() async {
    final out = <Question>[];
    for (final lesson in await lessons()) {
      out.addAll(await questionsFor(lesson.id));
    }
    return out;
  }

  Future<int> totalCount() async => (await allQuestions()).length;

  Future<List<Question>> search(String query) async {
    final q = query.trim().toLowerCase();
    if (q.length < 2) return const [];
    return (await allQuestions())
        .where((x) =>
            x.question.toLowerCase().contains(q) ||
            x.choices.any((c) => c.toLowerCase().contains(q)) ||
            x.explanation.toLowerCase().contains(q))
        .toList();
  }
}

final questionRepositoryProvider = Provider<QuestionRepository>(
  (ref) => QuestionRepository(),
);

final domainsProvider = FutureProvider<List<Domain>>(
  (ref) => ref.watch(questionRepositoryProvider).domains(),
);

final lessonsProvider = FutureProvider<List<Lesson>>(
  (ref) => ref.watch(questionRepositoryProvider).lessons(),
);

final domainLessonsProvider =
    FutureProvider.family<List<Lesson>, String>((ref, domainId) async {
  final all = await ref.watch(lessonsProvider.future);
  return all.where((l) => l.domainId == domainId).toList();
});

final lessonQuestionsProvider =
    FutureProvider.family<List<Question>, String>(
  (ref, id) => ref.watch(questionRepositoryProvider).questionsFor(id),
);

final allQuestionsProvider = FutureProvider<List<Question>>(
  (ref) => ref.watch(questionRepositoryProvider).allQuestions(),
);

/// Legacy provider names, mapped onto the lesson providers.
final categoriesProvider = lessonsProvider;
final categoryQuestionsProvider = lessonQuestionsProvider;
