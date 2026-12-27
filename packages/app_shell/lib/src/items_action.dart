import 'package:data_models/data_models.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:l10n/l10n.dart';

/// Something an app lets the listener do with what the library lists: with
/// all of a page (a section, a series), with one class, or with several
/// items picked from a page. The shell shows the buttons and does the
/// picking; it knows nothing of what any action does.
abstract class ItemsAction {
  const ItemsAction();

  IconData get icon;

  /// Its button's words: for all of a page, else ([ofPage] false) for one
  /// class or the items picked. [on] is what [isOn] says of it.
  String label(AppLocalizations words, {bool ofPage = false, bool on = false});

  /// Whether it was done with [target] already, for its button to say so.
  /// Watch what it depends on with [ref].
  bool isOn(WidgetRef ref, UserTarget target) => false;

  /// Does it. [page] is the page [targets] are on, or the only one of them.
  /// True when it was done, false when the listener thought better of it.
  Future<bool> run(
    BuildContext context,
    WidgetRef ref,
    List<UserTarget> targets, {
    required UserTarget page,
  });
}
