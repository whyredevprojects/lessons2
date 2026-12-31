import 'dart:async';

import 'package:app_shell/lecture_library.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

import 'answer_panel.dart';
import 'answer_source.dart';
import 'history.dart';
import 'play_moment.dart';
import 'search_source.dart';

/// The search, for `LibraryConfig.tabs`. What it finds opens over it, so that
/// Back returns to the results.
///
/// [pages] are of what [SearchOffers] offers, with paths under the tab's.
LibraryTab classSearchTab({List<GoRoute> pages = const []}) => LibraryTab(
  // Saved on listeners' devices as their start screen: never renamed.
  name: 'search',
  label: (words) => words.search,
  icon: Icons.search,
  selectedIcon: Icons.search,
  key: TestKeys.navSearch,
  opensLibraryPages: true,
  onReselected: (ref) => ref.read(_reselectedProvider.notifier).tapped(),
  route: GoRoute(
    path: '/search',
    builder: (context, state) => const SearchPage(),
    routes: pages,
  ),
);

/// Counts the taps on the search's tab while its page is on screen.
final _reselectedProvider = NotifierProvider<_Reselected, int>(_Reselected.new);

class _Reselected extends Notifier<int> {
  @override
  int build() => 0;

  void tapped() => state++;
}

/// How long the typing rests before the server is asked.
const _rest = Duration(milliseconds: 500);

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _field = TextEditingController();
  final _focus = FocusNode();
  final _scroll = ScrollController();
  Timer? _timer;
  String _text = '';
  Future<FoundInside>? _moments;

  /// What the server took the text to mean ([FoundInside.searchedFor]).
  String? _searchedFor;
  bool _allClasses = false;
  bool _allMoments = false;

  /// What the listener asked the AI before.
  List<SavedAnswer> _saved = const [];
  bool _allSaved = false;

  /// Whether the question in the box was opened from there: back leads to it.
  bool _opened = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadSaved());
  }

  Future<void> _loadSaved() async {
    final answers = ref.read(classAnswersProvider);
    final saved = await answers?.saved() ?? const [];
    // Another account's by now, or nobody's.
    if (!mounted || ref.read(classAnswersProvider) != answers) return;
    setState(() => _saved = saved);
  }

  void _open(SavedAnswer one) {
    FocusScope.of(context).unfocus();
    _field.text = one.question;
    _typed(one.question);
    _ask();
    setState(() => _opened = true);
  }

  void _linked(int id, Uri? link) => setState(() {
    _saved = [for (final x in _saved) x.id == id ? x.linked(link) : x];
  });

  void _example(String question) {
    _field.text = question;
    _typed(question);
    _ask();
  }

  void _clear() {
    _field.clear();
    _typed('');
  }

  @override
  void dispose() {
    _timer?.cancel();
    _field.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _typed(String value) {
    final text = value.trim();
    if (text == _text) return;
    _timer?.cancel();
    setState(() {
      _text = text;
      _moments = null;
      _searchedFor = null;
      _opened = false;
      _allClasses = _allMoments = false;
    });
    if (text.length > 1) _timer = Timer(_rest, _ask);
  }

  void _ask() {
    _timer?.cancel();
    if (_text.length < 2) return;
    final moments = ref.read(classSearchSourceProvider).moments(_text);
    // Not an arrow: setState refuses a callback that gives a future.
    setState(() {
      _moments = moments;
    });
    unawaited(
      moments.then((found) {
        if (!mounted || _moments != moments) return;
        setState(() => _searchedFor = found.searchedFor);
      }, onError: (_) {}),
    );
  }

  /// The answer the listener had to this before. One that depended on the day
  /// is saved under the name of what it was about.
  SavedAnswer? get _before {
    for (final text in [_text, ?_searchedFor]) {
      for (final one in _saved) {
        if (one.answers(text)) return one;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    // Other languages to show, or another language to name things in: what was
    // found is found again.
    ref.listen(classSearchSourceProvider, (_, _) {
      if (_moments != null) _ask();
    });
    ref.listen(classAnswersProvider, (_, _) {
      setState(() => _saved = const []);
      unawaited(_loadSaved());
    });
    // A second tap on the tab: to the box, for another search.
    ref.listen(_reselectedProvider, (_, _) {
      if (_scroll.hasClients) _scroll.jumpTo(0);
      _focus.requestFocus();
    });
    final source = ref.watch(classSearchSourceProvider);
    final offers = ref.watch(searchOffersProvider);
    final words = context.l10n;
    final asked = _text.length > 1;
    final pages = asked ? source.pages(_text) : const <FoundPage>[];
    final classes = asked ? source.classes(_text) : FoundClasses.none;
    const few = 4;
    final shown = _allClasses ? classes.length : classes.length.clamp(0, few);
    final page = Material(
      color: Theme.of(context).colorScheme.surface,
      child: CustomScrollView(
        controller: _scroll,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            sliver: SliverToBoxAdapter(child: _box(words)),
          ),
          if (!asked) ...[
            SliverToBoxAdapter(
              child: _Intro(
                hint: source.hint ?? words.searchHint,
                full: _saved.isEmpty,
                onExample: _example,
              ),
            ),
            if (offers.onEmpty case final build?)
              SliverToBoxAdapter(child: build(_example)),
            if (_saved.isNotEmpty)
              SliverToBoxAdapter(
                child: History(
                  saved: _saved,
                  all: _allSaved,
                  onAll: () => setState(() => _allSaved = true),
                  onOpen: _open,
                  delete: (id) async =>
                      await ref.read(classAnswersProvider)?.deleteSaved(id) ??
                      false,
                  share: (id) async =>
                      await ref.read(classAnswersProvider)?.share(id),
                  onLink: _linked,
                  onDeleted: (id) => setState(
                    () => _saved = [
                      if (id != null)
                        for (final one in _saved)
                          if (one.id != id) one,
                    ],
                  ),
                ),
              ),
            if (source.covered case final covered? when covered.all > 0)
              SliverToBoxAdapter(child: _Covered(covered)),
          ] else ...[
            // Its own for every question: an answer goes with what was asked.
            SliverToBoxAdapter(
              child: AnswerPanel(
                _text,
                key: ValueKey(_text),
                saved: _before,
                onSaved: (one) => setState(
                  () => _saved = [
                    one,
                    for (final old in _saved)
                      if (!old.answers(one.question)) old,
                  ],
                ),
                onLink: _linked,
                onReported: (id) => setState(
                  () => _saved = [
                    for (final one in _saved)
                      one.id == id ? one.asReported() : one,
                  ],
                ),
              ),
            ),
            if (offers.onQuestion case final build?)
              SliverToBoxAdapter(
                key: ValueKey((_text, 'offers')),
                child: build(_text, _searchedFor),
              ),
            if (pages.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                sliver: SliverToBoxAdapter(child: _Pages(pages)),
              ),
            if (classes.length > 0) ...[
              _Heading(words.searchByTitle),
              SliverList.builder(
                itemCount: shown,
                itemBuilder: (context, i) => _ClassRow(classes.at(i)),
              ),
              if (shown < classes.length)
                _More(
                  words.searchAllClasses(classes.length),
                  () => setState(() => _allClasses = true),
                ),
            ],
            _Heading(words.searchInside),
            FutureBuilder(
              key: ObjectKey(_moments),
              future: _moments,
              builder: (context, found) => _inside(words, found),
            ),
          ],
          const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
        ],
      ),
    );
    return PopScope(
      canPop: !_opened,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _clear();
      },
      child: page,
    );
  }

  Widget _box(AppLocalizations words) => TextField(
    controller: _field,
    focusNode: _focus,
    textInputAction: TextInputAction.search,
    onChanged: _typed,
    onSubmitted: (_) => _ask(),
    decoration: InputDecoration(
      hintText: words.searchBox,
      prefixIcon: const Icon(Icons.search),
      border: const OutlineInputBorder(),
      suffixIcon: _text.isEmpty
          ? null
          : IconButton(
              tooltip: words.clear,
              icon: const Icon(Icons.close),
              onPressed: _clear,
            ),
    ),
  );

  Widget _inside(AppLocalizations words, AsyncSnapshot<FoundInside> found) {
    if (found.hasError) {
      return SliverToBoxAdapter(
        child: ListTile(
          leading: const Icon(Icons.cloud_off_outlined),
          title: Text(words.searchNoConnection),
          trailing: TextButton(onPressed: _ask, child: Text(words.retry)),
        ),
      );
    }
    final inside = found.data;
    if (inside == null) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }
    final moments = inside.moments;
    final searchedFor = switch (inside.searchedFor) {
      final text? => _note(words.searchedFor(isolated(text))),
      null => null,
    };
    if (moments.isEmpty) {
      return SliverMainAxisGroup(
        slivers: [?searchedFor, _note(words.searchNothingInside)],
      );
    }
    const few = 10;
    final shown = _allMoments ? moments.length : moments.length.clamp(0, few);
    return SliverMainAxisGroup(
      slivers: [
        ?searchedFor,
        _note(words.searchByAi),
        SliverList.builder(
          itemCount: shown,
          itemBuilder: (context, i) => _MomentRow(moments[i]),
        ),
        if (shown < moments.length)
          _More(
            words.searchAllMoments(moments.length),
            () => setState(() => _allMoments = true),
          ),
      ],
    );
  }

  Widget _note(String text) => SliverToBoxAdapter(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    ),
  );
}

/// What the search can do, before one: without it a tab called Search passes
/// for a search of titles.
class _Intro extends ConsumerWidget {
  const _Intro({
    required this.hint,
    required this.full,
    required this.onExample,
  });

  final String hint;

  /// Less for whoever has asked before: their own questions come first.
  final bool full;
  final ValueChanged<String> onExample;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = context.l10n;
    final theme = Theme.of(context);
    final now = ref.watch(answersNowProvider).value;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, full ? 20 : 8, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (full) ...[
            Semantics(
              header: true,
              child: Text(words.searchIntro, style: theme.textTheme.titleLarge),
            ),
            const SizedBox(height: 8),
          ],
          Text(
            hint,
            style: full
                ? theme.textTheme.bodyLarge
                : theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
          ),
          if (full) ...[
            const SizedBox(height: 20),
            Text(words.searchTry, style: theme.textTheme.titleSmall),
            for (final question in [
              words.searchExampleJoy,
              words.searchExampleWorld,
              words.searchExampleDavening,
            ])
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.search),
                title: Text(question),
                onTap: () => onExample(question),
              ),
          ],
          // Not when they have run out: what can't be had isn't offered.
          if (full && now != null && now.why == null) ...[
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Icon(
                  Icons.auto_awesome_outlined,
                  size: 20,
                  color: theme.colorScheme.primary,
                ),
                Expanded(
                  child: Text(
                    now.signedIn
                        ? words.searchAnswerIntro
                        : words.searchAnswerIntroSignIn,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// How much of the library can be searched inside so far. It asks for no money:
/// the stores forbid it.
class _Covered extends StatelessWidget {
  const _Covered(this.covered);

  final ({int inside, int all}) covered;

  @override
  Widget build(BuildContext context) {
    final (:inside, :all) = covered;
    // Not 100 before it is all of them, nor 0 once there are some.
    final percent = inside == 0 ? 0 : (inside * 100 ~/ all).clamp(1, 100);
    final style = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.searchCovered(inside, all, percent), style: style),
          const SizedBox(height: 8),
          ExcludeSemantics(
            child: LinearProgressIndicator(
              value: inside / all,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          if (inside < all) ...[
            const SizedBox(height: 8),
            Text(context.l10n.searchCoverGrows, style: style),
          ],
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
    sliver: SliverToBoxAdapter(
      child: Semantics(
        header: true,
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      ),
    ),
  );
}

class _More extends StatelessWidget {
  const _More(this.text, this.onPressed);

  final String text;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    sliver: SliverToBoxAdapter(
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton(onPressed: onPressed, child: Text(text)),
      ),
    ),
  );
}

class _Pages extends StatelessWidget {
  const _Pages(this.pages);

  final List<FoundPage> pages;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 4,
    children: [
      for (final page in pages)
        ActionChip(
          // A series often has the name of the sefer it is on.
          avatar: page.target is SeriesUserTarget
              ? const Icon(Icons.playlist_play)
              : null,
          label: Text(
            joinIsolated([page.title, context.l10n.classCount(page.count)]),
          ),
          onPressed: () => navigateToTarget(context, page.target),
        ),
    ],
  );
}

class _ClassRow extends StatelessWidget {
  const _ClassRow(this.lecture);

  final Lecture lecture;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(lecture.title),
    subtitle: switch (lecture.subtitle) {
      final subtitle? => Text(subtitle),
      null => null,
    },
    onTap: () => navigateToTarget(context, UserTarget.lecture(lecture.id)),
  );
}

/// Opens the class and plays it from there.
class _MomentRow extends ConsumerWidget {
  const _MomentRow(this.moment);

  final FoundMoment moment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final FoundMoment(:lecture, :at, :title) = moment;
    return ListTile(
      leading: const Icon(Icons.play_arrow),
      title: Text(directed(title)),
      subtitle: Text(
        joinIsolated([ltr(clockTime(at)), lecture.title, ?lecture.subtitle]),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: () => playMoment(context, ref, moment),
    );
  }
}
