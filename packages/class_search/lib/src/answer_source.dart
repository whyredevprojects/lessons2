import 'package:flutter/widgets.dart' show BuildContext;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'search_source.dart';

/// Why there is no answer: everyone's money for the month or the day is
/// spent, or this listener's answers are; or what the names say.
enum AnswerRefusal {
  month,
  day,
  userMonth,
  userDay,
  signIn,
  short,
  failed;

  /// When there are answers again; null when waiting is not what it takes.
  /// The server counts its days in UTC.
  DateTime? back(DateTime now) {
    final utc = now.toUtc();
    return switch (this) {
      day || userDay => DateTime.utc(utc.year, utc.month, utc.day + 1),
      month || userMonth => DateTime.utc(utc.year, utc.month + 1),
      _ => null,
    };
  }
}

class AnswerRefused implements Exception {
  const AnswerRefused(this.why);

  final AnswerRefusal why;

  @override
  String toString() => 'AnswerRefused(${why.name})';
}

/// How answers stand for this listener now.
final class AnswersNow {
  const AnswersNow({required this.signedIn, this.why, this.leftToday});

  final bool signedIn;

  /// Why none can be had, for everyone or for them.
  final AnswerRefusal? why;

  /// Theirs; null while nobody is signed in.
  final int? leftToday;
}

/// Part of an answer's paragraph: words, or the number of a source.
typedef AnswerPiece = ({String text, int? source});

/// A place in a class that an answer rests on.
final class AnswerSource {
  const AnswerSource({
    required this.number,
    required this.at,
    required this.title,
    this.moment,
  });

  final int number;
  final Duration at;
  final String title;

  /// Null when the app doesn't have the class: one newer than its catalog.
  final FoundMoment? moment;
}

final class ClassAnswer {
  const ClassAnswer({
    required this.paragraphs,
    required this.sources,
    this.key,
  });

  /// None when nothing in the classes is near the question.
  final List<List<AnswerPiece>> paragraphs;
  final List<AnswerSource> sources;

  /// What the server knows it by, to report it; null when nothing was written.
  final String? key;
}

/// Answers written by AI from the classes. Each costs money, so one is only
/// ever asked for by a tap, by someone signed in.
abstract interface class ClassAnswers {
  /// Null when there are none to be had: with no connection, say.
  Future<AnswersNow?> now();

  /// Throws [AnswerRefused].
  Future<ClassAnswer> ask(String text);

  /// Tells whoever runs the archive that something is wrong with the answer
  /// to [text] with this [key]. False when it didn't get there.
  Future<bool> report(String text, String key);

  /// The email address of whoever runs the archive, to write to about an
  /// answer.
  String get contact;

  /// The page on asking in one's own AI instead, for when these run out; null
  /// for none.
  Uri? get ownAi;

  /// Opens the app's sign-in, and comes back.
  void signIn(BuildContext context);
}

/// The app's own; null for a search without answers.
final classAnswersProvider = Provider<ClassAnswers?>((ref) => null);
