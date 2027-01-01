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
    this.saved,
    this.link,
    this.question,
  });

  /// None when nothing in the classes is near the question.
  final List<List<AnswerPiece>> paragraphs;
  final List<AnswerSource> sources;

  /// What the server knows it by, to report it; null when nothing was written.
  final String? key;

  /// The listener's own copy on the server; null when none was kept.
  final ({int id, DateTime at})? saved;

  /// Of its public page, when the listener made one.
  final Uri? link;

  /// The question as the server took it, when it depended on the day: "this
  /// week's parsha" by its name, which it is saved and shared under.
  final String? question;

  ClassAnswer linked(Uri? link) => ClassAnswer(
    paragraphs: paragraphs,
    sources: sources,
    key: key,
    saved: saved,
    link: link,
    question: question,
  );
}

/// A question the listener asked before, with its answer. The server keeps it
/// [kept] from when they asked, and a public one for as long as it is that.
final class SavedAnswer {
  const SavedAnswer({
    required this.id,
    required this.at,
    required this.question,
    required this.answer,
    this.reported = false,
  });

  static const kept = Duration(days: 30);

  final int id;
  final DateTime at;
  final String question;
  final ClassAnswer answer;

  /// Whether the listener reported it: nobody else is given it, and they can
  /// ask again.
  final bool reported;

  /// It is not public any more either.
  SavedAnswer asReported() => SavedAnswer(
    id: id,
    at: at,
    question: question,
    answer: answer.linked(null),
    reported: true,
  );

  SavedAnswer linked(Uri? link) => SavedAnswer(
    id: id,
    at: at,
    question: question,
    answer: answer.linked(link),
    reported: reported,
  );

  static final _marks = RegExp('[\u0591-\u05C7\'"`׳״‘-‟′″]');
  static final _rest = RegExp(r'[^\p{L}\p{N}]+', unicode: true);
  static String _same(String text) =>
      text.toLowerCase().replaceAll(_marks, '').replaceAll(_rest, ' ').trim();

  /// Whether [text] is this question, in other capitals or signs. The server
  /// knows a question by a little more than this; one missed here is given
  /// again by it, at no cost.
  bool answers(String text) => same(text, question);

  static bool same(String a, String b) => _same(a) == _same(b);
}

/// Answers written by AI from the classes. Each costs money, so one is only
/// ever asked for by a tap, by someone signed in.
abstract interface class ClassAnswers {
  /// Null when there are none to be had: with no connection, say.
  Future<AnswersNow?> now();

  /// Throws [AnswerRefused].
  Future<ClassAnswer> ask(String text);

  /// What the listener asked before, the last first; empty when nobody is
  /// signed in or it can't be had.
  Future<List<SavedAnswer>> saved();

  /// Deletes one of them by its [id], or with null all. False when that is not
  /// certain.
  Future<bool> deleteSaved(int? id);

  /// Makes the saved answer of this [id] public, for whoever has the link: a
  /// page on the site. Null when that failed.
  Future<Uri?> share(int id);

  /// Takes it down. False when that is not certain.
  Future<bool> unshare(int id);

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
