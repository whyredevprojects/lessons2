import 'package:data_models/data_models.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Something with a page of its own, found by its name: a speaker, a sefer,
/// a series.
final class FoundPage {
  const FoundPage({
    required this.target,
    required this.title,
    required this.count,
  });

  final UserTarget target;
  final String title;

  /// Classes on it.
  final int count;
}

/// Classes, each made when it is shown: a short word can find thousands.
final class FoundClasses {
  const FoundClasses(this.length, this.at);

  static final none = FoundClasses(0, (i) => throw RangeError.index(i, []));

  final int length;
  final Lecture Function(int index) at;
}

/// A place in a class, found by what is said there.
final class FoundMoment {
  const FoundMoment({
    required this.lecture,
    required this.at,
    required this.title,
  });

  final Lecture lecture;
  final Duration at;
  final String title;
}

/// What is said inside the classes on a text, nearest in meaning first.
final class FoundInside {
  const FoundInside(this.moments, {this.searchedFor});

  final List<FoundMoment> moments;

  /// What was looked for in place of the text, when that depended on the day:
  /// "this week's parsha" by its name. Else null.
  final String? searchedFor;
}

/// What an app can search. The first two are asked on every change of the
/// text, and answered from the device.
abstract interface class ClassSearchSource {
  /// What can be typed, under the empty box, in the interface's language;
  /// null for the words of an archive of many teachers.
  String? get hint;

  /// How many of the app's classes [moments] can find something in; null to
  /// say nothing of it.
  ({int inside, int all})? get covered;

  /// Best first.
  List<FoundPage> pages(String text);

  /// Classes by their titles, best first.
  FoundClasses classes(String text);

  /// What is said inside the classes. Throws when it can't be asked: with no
  /// connection, say.
  Future<FoundInside> moments(String text);
}

/// The app's own; there is no search without one.
final classSearchSourceProvider = Provider<ClassSearchSource>(
  (ref) => throw UnimplementedError('classSearchSourceProvider'),
);

/// What a feature of its own adds to the search page.
final class SearchOffers {
  const SearchOffers({this.onQuestion, this.onEmpty});

  /// Over the results, under "Answer with AI". With what the server took the
  /// text to mean, once it said so ([FoundInside.searchedFor]).
  final Widget Function(String text, String? searchedFor)? onQuestion;

  /// Under the empty box, before what the listener asked. [search] fills the
  /// box in.
  final Widget Function(ValueChanged<String> search)? onEmpty;
}

/// None by default.
final searchOffersProvider = Provider<SearchOffers>(
  (ref) => const SearchOffers(),
);
