import 'dart:math';

/// Question bank data models. The bank ships as offline JSON assets: a manifest
/// that lists the five AZ-104 domains and their lessons, and one JSON file per
/// lesson.
class Question {
  const Question({
    required this.id,
    required this.lessonId,
    required this.question,
    required this.choices,
    required this.answerIndex,
    required this.explanation,
    required this.source,
  });

  final String id;
  final String lessonId;
  final String question;
  final List<String> choices;
  final int answerIndex;
  final String explanation;

  /// Human-readable source reference, always an official Microsoft Learn page.
  final String source;

  /// Copy with the answer choices in random order (answerIndex remapped).
  /// Questions whose choices refer to each other ("all of the above", "both",
  /// "none of these") keep their authored order.
  Question shuffled(Random rnd) {
    final linked = RegExp(r'\b(above|both|none of|all of|neither)\b',
        caseSensitive: false);
    if (choices.any((c) => linked.hasMatch(c))) return this;
    final order = List<int>.generate(choices.length, (i) => i)..shuffle(rnd);
    return Question(
      id: id,
      lessonId: lessonId,
      question: question,
      choices: [for (final i in order) choices[i]],
      answerIndex: order.indexOf(answerIndex),
      explanation: explanation,
      source: source,
    );
  }

  factory Question.fromJson(String lessonId, Map<String, dynamic> json) {
    return Question(
      id: json['id'] as String,
      lessonId: lessonId,
      question: json['q'] as String,
      choices: (json['choices'] as List<dynamic>).cast<String>(),
      answerIndex: json['answer'] as int,
      explanation: json['explanation'] as String,
      source: json['source'] as String,
    );
  }
}

/// One lesson of one domain. The lesson is the unit a user practises and the
/// unit the free tier is counted in.
class Lesson {
  const Lesson({
    required this.id,
    required this.domainId,
    required this.title,
    required this.titleAr,
    required this.subtitle,
    required this.subtitleAr,
    required this.icon,
    this.count = 0,
  });

  final String id;
  final String domainId;
  final String title;
  final String titleAr;
  final String subtitle;
  final String subtitleAr;

  /// Material icon name, mapped in the UI layer.
  final String icon;

  /// Number of questions in the lesson's bank.
  final int count;

  String titleIn(String languageCode) =>
      languageCode == 'ar' && titleAr.isNotEmpty ? titleAr : title;
  String subtitleIn(String languageCode) =>
      languageCode == 'ar' && subtitleAr.isNotEmpty ? subtitleAr : subtitle;

  Lesson withCount(int n) => Lesson(
        id: id,
        domainId: domainId,
        title: title,
        titleAr: titleAr,
        subtitle: subtitle,
        subtitleAr: subtitleAr,
        icon: icon,
        count: n,
      );

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: json['id'] as String,
      domainId: json['domain'] as String,
      title: json['title'] as String,
      titleAr: json['titleAr'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      subtitleAr: json['subtitleAr'] as String? ?? '',
      icon: json['icon'] as String? ?? 'school',
    );
  }
}

/// One of the five AZ-104 skill domains, with its exam weight.
class Domain {
  const Domain({
    required this.id,
    required this.title,
    required this.titleAr,
    required this.subtitle,
    required this.subtitleAr,
    required this.icon,
    required this.weight,
    required this.lessonIds,
  });

  final String id;
  final String title;
  final String titleAr;
  final String subtitle;
  final String subtitleAr;
  final String icon;

  /// Exam weight as Microsoft publishes it, e.g. "20-25".
  final String weight;
  final List<String> lessonIds;

  String titleIn(String languageCode) =>
      languageCode == 'ar' && titleAr.isNotEmpty ? titleAr : title;
  String subtitleIn(String languageCode) =>
      languageCode == 'ar' && subtitleAr.isNotEmpty ? subtitleAr : subtitle;

  factory Domain.fromJson(Map<String, dynamic> json) {
    return Domain(
      id: json['id'] as String,
      title: json['title'] as String,
      titleAr: json['titleAr'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      subtitleAr: json['subtitleAr'] as String? ?? '',
      icon: json['icon'] as String? ?? 'school',
      weight: json['weight'] as String? ?? '',
      lessonIds:
          (json['lessons'] as List<dynamic>? ?? const []).cast<String>(),
    );
  }
}

/// Legacy name kept so the screens that predate the domain/lesson split still
/// compile while they are migrated; a lesson is what those screens list.
typedef QuizCategory = Lesson;
