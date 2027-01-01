import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:l10n/l10n.dart';

import 'goal.dart';

/// What a goal is made of: classes, chapters of a text. It knows what its
/// items' ids name, what being done with one means, and how to go on with
/// it; the store, the tab, the goal's page and the sheet that sets one are
/// the same for all.
abstract class GoalKind {
  const GoalKind();

  /// Saved with its goals: never renamed.
  String get id;
  IconData get icon;

  /// Of the button that goes on with one.
  IconData get openIcon;
  IconData openIconOf(String itemId) => openIcon;

  /// "3 classes".
  String count(AppLocalizations words, int items);

  /// "3 of 12 classes".
  String progress(AppLocalizations words, int done, int total);

  /// Of the items about to be a goal, [done] are done already.
  String doneAlready(AppLocalizations words, int done);

  /// More than this is a lot for one goal.
  int get big;

  /// Where to look for something to set as a goal.
  String browse(AppLocalizations words);
  String get browseLocation;

  ProviderListenable<AsyncValue<GoalStatus>> status(String goalId);

  /// What a page that goals were set from ([Goal.sources]) has now, in order.
  /// Watch what that depends on: the goals follow it.
  ProviderListenable<AsyncValue<List<GoalItem>>> itemsOf(String source);

  /// Those of [ids] that are done.
  Future<Set<String>> doneOf(Read read, Iterable<String> ids);

  /// Marks [items] done, or not. [longAgo]: at some time or other, rather
  /// than now.
  Future<void> setDone(
    Read read,
    List<GoalItem> items, {
    required bool done,
    bool longAgo = false,
  });

  /// Goes on with [goal] at [itemId]. False when that can't be opened.
  Future<bool> open(
    BuildContext context,
    WidgetRef ref,
    Goal goal,
    String itemId,
  );

  /// Watches whether [itemId] is what the listener is at now.
  bool isCurrent(WidgetRef ref, String itemId) => false;

  /// An item's name, and what else its row says. Null while loading.
  ProviderListenable<AsyncValue<ItemWords>> words(GoalItem item);

  /// What can be chosen for a goal of [itemIds], as rows; null for nothing.
  Widget? settings(
    List<String> itemIds,
    Map<String, String> options,
    ValueChanged<Map<String, String>> onChanged,
  ) => null;

  /// A button beside "Continue"; null for none.
  Widget? secondAction(Goal goal, GoalStatus status) => null;
}

/// Reads a provider: a ref's `read`, or a container's, for what outlives
/// the widget that asked.
typedef Read = T Function<T>(ProviderListenable<T> provider);

/// An item, in words.
typedef ItemWords = ({String title, String? subtitle});
