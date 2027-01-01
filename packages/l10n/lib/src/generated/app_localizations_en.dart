// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get remove => 'Remove';

  @override
  String get retry => 'Retry';

  @override
  String get more => 'More';

  @override
  String get play => 'Play';

  @override
  String get pause => 'Pause';

  @override
  String get stop => 'Stop';

  @override
  String get back10 => 'Back 10s';

  @override
  String get forward10 => 'Forward 10s';

  @override
  String get home => 'Home';

  @override
  String get classes => 'Classes';

  @override
  String get text => 'Text';

  @override
  String get library => 'Library';

  @override
  String get favorites => 'Favorites';

  @override
  String get downloads => 'Downloads';

  @override
  String get settings => 'Settings';

  @override
  String get about => 'About';

  @override
  String get contents => 'Contents';

  @override
  String get download => 'Download';

  @override
  String get downloaded => 'Downloaded';

  @override
  String get downloading => 'Downloading';

  @override
  String get wifiOnly => 'Wi-Fi only';

  @override
  String get automaticDownloads => 'Automatic downloads';

  @override
  String get appLanguage => 'App language';

  @override
  String get deviceLanguage => 'Device language';

  @override
  String get classLanguages => 'Languages of the classes';

  @override
  String classesOnlyIn(String languages) {
    return 'Classes in $languages only';
  }

  @override
  String get languageStaysOn => 'At least one stays on.';

  @override
  String noLanguageShown(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$countString classes with no language, such as niggunim, always show.',
      one: '1 class with no language always shows.',
    );
    return '$_temp0';
  }

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHebrew => 'Hebrew';

  @override
  String get languageYiddish => 'Yiddish';

  @override
  String get listening => 'Listening';

  @override
  String get browse => 'Browse';

  @override
  String get autoplay => 'Autoplay';

  @override
  String get autoplayDetail => 'Play the next class when one ends';

  @override
  String minutes(int minutes) {
    return '$minutes min';
  }

  @override
  String hours(int hours) {
    return '$hours h';
  }

  @override
  String hoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String minutesShort(int minutes) {
    return '${minutes}m';
  }

  @override
  String hoursShort(int hours) {
    return '${hours}h';
  }

  @override
  String hoursMinutesShort(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String classCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString classes',
      one: '1 class',
    );
    return '$_temp0';
  }

  @override
  String get noClasses => 'no classes';

  @override
  String chapterCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString chapters',
      one: '1 chapter',
    );
    return '$_temp0';
  }

  @override
  String partCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString parts';
  }

  @override
  String partCountMore(String parts, int more) {
    return '$parts · $more more';
  }

  @override
  String get loadingCompletion => 'Loading completion state';

  @override
  String get markIncomplete => 'Mark incomplete';

  @override
  String get markComplete => 'Mark complete';

  @override
  String get resources => 'Resources';

  @override
  String get autoDownloadIntro =>
      'Classes you listen to, and the ones after them, are saved on this device so they play without a connection. They don\'t appear in your downloads, and older ones are removed to make room.';

  @override
  String get autoDownloadDetail =>
      'After 25 seconds of a class, save it and the next ones';

  @override
  String get downloadAhead => 'Download ahead';

  @override
  String downloadAheadValue(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString classes after the one you\'re playing',
      one: '1 class after the one you\'re playing',
      zero: 'Only the class you\'re playing',
    );
    return '$_temp0';
  }

  @override
  String get keepUpTo => 'Keep up to';

  @override
  String keepUpToValue(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString classes; the oldest go first';
  }

  @override
  String get wifiOnlyDetail =>
      'Wait for Wi-Fi before downloading automatically';

  @override
  String removeAutoDownloads(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Remove automatic downloads ($countString)';
  }

  @override
  String get ownDownloadsKept =>
      'Classes you download yourself are never removed automatically.';

  @override
  String get recentlyPlayed => 'Recently Played';

  @override
  String get viewAll => 'View All';

  @override
  String get noFavorites => 'No favorites yet';

  @override
  String get noFavoritesDetail =>
      'Tap the heart icon on a lecture or series to save it here.';

  @override
  String get exploreLibrary => 'Explore Library';

  @override
  String get noContent => 'No content available';

  @override
  String get noRecents => 'No recent lectures';

  @override
  String get noRecentsDetail => 'Lectures you play will appear here.';

  @override
  String get justNow => 'Just now';

  @override
  String minutesAgo(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '${countString}m ago';
  }

  @override
  String hoursAgo(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '${countString}h ago';
  }

  @override
  String get yesterday => 'Yesterday';

  @override
  String daysAgo(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '${countString}d ago';
  }

  @override
  String weeksAgo(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '${countString}w ago';
  }

  @override
  String get backToNowPlaying => 'Back to now playing';

  @override
  String get nowPlaying => 'Now playing';

  @override
  String moreItems(String label, int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$label, $countString items',
      one: '$label, 1 item',
    );
    return '$_temp0';
  }

  @override
  String get extraNotice =>
      'This is listed under More: it\'s kept available but isn\'t part of the main list.';

  @override
  String get somethingWrong => 'Something went wrong';

  @override
  String downloadItem(String title) {
    return 'Download $title';
  }

  @override
  String cancelDownloadItem(String title, int percent) {
    return 'Cancel download $title ($percent%)';
  }

  @override
  String cancelDownloadPercent(int percent) {
    return 'Cancel download ($percent%)';
  }

  @override
  String downloadedItem(String title) {
    return 'Downloaded $title';
  }

  @override
  String get removeDownload => 'Remove download';

  @override
  String get cancelDownload => 'Cancel download';

  @override
  String nowTopic(String topic) {
    return 'Now: $topic';
  }

  @override
  String get topics => 'Topics';

  @override
  String get playbackSpeed => 'Playback speed';

  @override
  String downloadNext(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Download next $countString';
  }

  @override
  String get downloadAll => 'Download all';

  @override
  String downloadMore(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Download $countString more';
  }

  @override
  String downloadingOf(int done, int total) {
    return 'Downloading… $done of $total downloaded';
  }

  @override
  String allDownloaded(int total) {
    return 'All $total downloaded';
  }

  @override
  String downloadedOf(int done, int total) {
    return '$done of $total downloaded';
  }

  @override
  String aboutLength(String length) {
    return 'About $length';
  }

  @override
  String removeAllCount(int total) {
    return 'Remove all $total';
  }

  @override
  String get pageNotFound => 'Page Not Found';

  @override
  String get offState => 'Off';

  @override
  String get onState => 'On';

  @override
  String aheadCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString ahead';
  }

  @override
  String keepsUpTo(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'keeps up to $countString';
  }

  @override
  String get removeFromFavorites => 'Remove from favorites';

  @override
  String get removeFromRecents => 'Remove from recents';

  @override
  String classesInSeries(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString classes in this series',
      one: '1 class in this series',
    );
    return '$_temp0';
  }

  @override
  String classesListedHere(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString classes listed here',
      one: '1 class listed here',
    );
    return '$_temp0';
  }

  @override
  String error(String error) {
    return 'Error: $error';
  }

  @override
  String get downloadLocation => 'Download location';

  @override
  String get appStorage => 'App storage (default)';

  @override
  String get pickedFolder => 'Picked folder';

  @override
  String get pickFolderDetail =>
      'Pick a folder to see downloads in your files app. Changes apply to future downloads only.';

  @override
  String get futureDownloadsOnly => 'Changes apply to future downloads only.';

  @override
  String get change => 'Change';

  @override
  String get useAppStorage => 'Use app storage';

  @override
  String downloadingCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Downloading ($countString)';
  }

  @override
  String get cancelAll => 'Cancel all';

  @override
  String get noDownloads => 'No downloads yet.';

  @override
  String get deleteAll => 'Delete all';

  @override
  String privacyPolicy(String address) {
    return 'Privacy policy: $address';
  }

  @override
  String get feedbackTitle => 'Feedback';

  @override
  String get feedbackDetail =>
      'An idea, a mistake, something that doesn’t work: we’d like to hear it.';

  @override
  String feedbackWrite(String address) {
    return 'Write to $address';
  }

  @override
  String get emailCopied => 'No email app opened. The address is copied.';

  @override
  String get moreAiTitle => 'Want more?';

  @override
  String get moreAiDetail =>
      'We’re thinking of offering extra AI for a fee. It isn’t available yet, but if enough people want it, we’ll build it. Interested? Let us know.';

  @override
  String moreAiWrite(String address) {
    return 'Write to $address';
  }

  @override
  String get setStartScreen => 'Set start screen';

  @override
  String openAppTo(String label) {
    return 'Open the app to $label by default?';
  }

  @override
  String get setAction => 'Set';

  @override
  String get downloadNotOriginal =>
      'Your download of this class is not the original. To switch, remove it and download it again.';

  @override
  String get downloadIsOriginal =>
      'Your download of this class is the original. To switch, remove it and download it again.';

  @override
  String get listenToIt => 'Listen to it';

  @override
  String get listenToOriginal => 'Listen to the original';

  @override
  String downloadsInProgress(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Downloads ($countString in progress)';
  }

  @override
  String downloadClassesQuestion(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Download $countString classes?';
  }

  @override
  String downloadCapped(int pending, int batch) {
    return '$pending classes here aren\'t downloaded yet. This downloads the first $batch; download the rest afterwards.';
  }

  @override
  String aboutAudio(String length) {
    return 'About $length of audio.';
  }

  @override
  String downloadingClasses(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Downloading $countString classes',
      one: 'Downloading 1 class',
    );
    return '$_temp0';
  }

  @override
  String get view => 'View';

  @override
  String removeDownloadsQuestion(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Remove $countString downloads?',
      one: 'Remove 1 download?',
    );
    return '$_temp0';
  }

  @override
  String get removeDownloadsDetail =>
      'The files are deleted from this device. You can still stream the classes, or download them again.';

  @override
  String get playbackFailed => 'Playback failed. Please try again.';

  @override
  String get summary => 'Summary';

  @override
  String get notesChapters => 'Chapters';

  @override
  String get writeup => 'Write-up';

  @override
  String get notesLanguage => 'Language of the notes';

  @override
  String get playFromHere => 'play from here';

  @override
  String chapterNumber(int number) {
    return 'Chapter $number';
  }

  @override
  String get chooseShiur => 'Choose a shiur';

  @override
  String shiurCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shiurim',
      one: '1 shiur',
    );
    return '$_temp0';
  }

  @override
  String partsOnChapter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parts',
      one: '1 part',
    );
    return '$_temp0';
  }

  @override
  String partNumber(String number) {
    return 'Part $number';
  }

  @override
  String get notWholeText => 'Not the whole text';

  @override
  String get noFollowAlong => 'Doesn\'t follow along in the text';

  @override
  String get startShiur => 'Start';

  @override
  String get continueShiur => 'Continue';

  @override
  String continueShiurFrom(String time) {
    return 'Continue from $time';
  }

  @override
  String get anotherShiur => 'another shiur';

  @override
  String get noneOnLine => 'This shiur doesn\'t read this line';

  @override
  String get noneOnChapter => 'Your shiur isn\'t on this chapter';

  @override
  String playingInstead(String reason, String playing) {
    return '$reason; playing $playing.';
  }

  @override
  String get smallerText => 'Smaller text';

  @override
  String get largerText => 'Larger text';

  @override
  String get themeAuto => 'Auto';

  @override
  String get themeLight => 'Light';

  @override
  String get themePaper => 'Paper';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeAutoDetail => 'Auto theme, follows the device';

  @override
  String themeNamed(String name) {
    return '$name theme';
  }

  @override
  String get readingOptions => 'Reading options';

  @override
  String get startOfClass => 'Start of class';

  @override
  String get startOfChapterInClass => 'Start of this chapter in the class';

  @override
  String startLabel(String start, String time, String before) {
    return '$start · $time before $before';
  }

  @override
  String get thisLine => 'this line';

  @override
  String get thisBlock => 'this block';

  @override
  String get playClassFromLine => 'Play the class from this line';

  @override
  String get playFromLine => 'Play from this line';

  @override
  String playFromLineHint(String hint) {
    return 'Play from this line ($hint)';
  }

  @override
  String get follow => 'Follow';

  @override
  String get followDetail =>
      'Follow along: highlight and scroll to the line being discussed; tapping a line plays it';

  @override
  String get partsOfShiur => 'Parts of this shiur';

  @override
  String get continueReading => 'Continue reading';

  @override
  String get nowListening => 'Listening';

  @override
  String get nowPaused => 'Paused';

  @override
  String get continueListening => 'Continue listening';

  @override
  String get finishedClass => 'Finished';

  @override
  String get recentlyRead => 'recently read';

  @override
  String recentlyReadIn(String part) {
    return 'recently read in $part';
  }

  @override
  String get recentlyListened => 'recently listened';

  @override
  String recentlyListenedIn(String part) {
    return 'recently listened in $part';
  }

  @override
  String moreOf(String what) {
    return 'More: $what';
  }

  @override
  String percentHeard(int percent) {
    return '$percent% heard';
  }

  @override
  String get hideSections => 'Hide sections';

  @override
  String get showSections => 'Show sections';

  @override
  String get classUnavailable => 'That class is not available right now.';

  @override
  String allClassesOnChapter(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'All $countString classes on this chapter';
  }

  @override
  String get noChapters => 'This book has no chapters yet';

  @override
  String get classesBeside =>
      'Classes on what comes before or after, that go on into this';

  @override
  String classLaterHere(String chapter, String time) {
    return '$chapter, then here from $time';
  }

  @override
  String classUntilHere(String time, String chapter) {
    return 'Here until $time, then $chapter';
  }

  @override
  String fromStartOfClass(String time) {
    return 'From start of class ($time earlier)';
  }

  @override
  String fromStartOfChapter(String time) {
    return 'From start of this chapter in the class ($time earlier)';
  }

  @override
  String playFrom(String time) {
    return 'Play from $time';
  }

  @override
  String get notInLibrary => 'Not in the library';

  @override
  String get sectionHeadings => 'Section headings';

  @override
  String get studyGuide => 'Study guide';

  @override
  String get reading => 'Reading';

  @override
  String get studyGuides => 'Study guides';

  @override
  String get studyGuidesDetail =>
      'The class explained with the text, where available.';

  @override
  String get studyGuidesWithTranslation =>
      'The class translated and explained with the text, where available.';

  @override
  String get noGuideForClass =>
      'No study guide for this class; showing the text';

  @override
  String get studyGuideView => 'Study guide view';

  @override
  String get translationInGuide => 'Translation in the study guide';

  @override
  String get translationInGuideDetail =>
      'The passages\' English, phrase by phrase.';

  @override
  String get scrollTogetherDetail =>
      'Scrolling one brings the other to the same passage.';

  @override
  String get guideTranslationBeside =>
      'Translation and explanation of the class, beside the text.';

  @override
  String get guideTranslationUnder =>
      'Translation and explanation of the class, under the text.';

  @override
  String get guideExplanationBeside =>
      'Explanation of the class, beside the text.';

  @override
  String get guideExplanationUnder =>
      'Explanation of the class, under the text.';

  @override
  String get needsConnection => 'Needs a connection the first time.';

  @override
  String get checkingGuide => 'Checking for a study guide…';

  @override
  String get noGuideOnChapter =>
      'None of the classes on this chapter has a study guide.';

  @override
  String classesNotice(int count, String numbers, String notice) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Classes $numbers: $notice',
      one: 'Class $numbers: $notice',
    );
    return '$_temp0';
  }

  @override
  String get guideOnlySome =>
      'Only for classes that have a study guide. Turn it on and it shows when you play one.';

  @override
  String guideOnlySomeList(String list) {
    return 'Only for classes that have a study guide ($list). Turn it on and it shows when you play one.';
  }

  @override
  String seriesChapters(String series, int count, String ranges) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$series: chapters $ranges',
      one: '$series: chapter $ranges',
    );
    return '$_temp0';
  }

  @override
  String continuesInChapter(int number) {
    return 'chapter $number';
  }

  @override
  String classOrdinalAt(int ordinal, String time) {
    return 'Class $ordinal · $time';
  }

  @override
  String classOrdinal(int ordinal) {
    return 'Class $ordinal';
  }

  @override
  String get section => 'section';

  @override
  String playThis(String what, String time) {
    return 'Play this $what from $time';
  }

  @override
  String playThisClass(String what, int ordinal, String time) {
    return 'Play this $what, class $ordinal, from $time';
  }

  @override
  String get showInGuide => 'Show in guide';

  @override
  String get translation => 'Translation';

  @override
  String get nowReading => 'Now reading';

  @override
  String get showInTheText => 'show in the text';

  @override
  String get keepTogether => 'Keep text and guide together';

  @override
  String textPercent(int percent) {
    return 'Text $percent%';
  }

  @override
  String get dividerLabel => 'Text and study guide divider';

  @override
  String get aiDraft => 'AI draft';

  @override
  String get draft => 'Draft';

  @override
  String get editedAiDraft => 'Edited AI draft';

  @override
  String get edited => 'Edited';

  @override
  String get reviewed => 'Reviewed';

  @override
  String get notReviewed => 'not reviewed';

  @override
  String get textChanged =>
      'The chapter\'s text has changed since this guide was written.';

  @override
  String get chapterOverview => 'Chapter overview';

  @override
  String get hearSumUp => 'Hear him sum it up';

  @override
  String playSection(String time) {
    return 'Play this section from $time';
  }

  @override
  String playSectionClass(String ordinal, String time) {
    return 'Play this section, class $ordinal, from $time';
  }

  @override
  String get inShort => 'In short:';

  @override
  String get beingRead => 'Being read';

  @override
  String get showInText => 'Show in text';

  @override
  String get noClassCovers => 'No class recording covers this passage';

  @override
  String get open => 'Open';

  @override
  String openContentsOf(String title) {
    return '$title, open contents';
  }

  @override
  String get foldSection => 'Fold section';

  @override
  String classContinuesIn(String chapter) {
    return 'The class continues in $chapter';
  }

  @override
  String get kindExplanation => 'Explanation';

  @override
  String get kindMashal => 'Mashal';

  @override
  String get kindKeypoint => 'Key point';

  @override
  String get kindQuestion => 'Question';

  @override
  String get kindStory => 'Story';

  @override
  String get kindAvodah => 'In practice';

  @override
  String get kindAside => 'Aside';

  @override
  String get kindDigression => 'Digression';

  @override
  String get kindRecap => 'Recap';

  @override
  String get keypointLead => 'Key point:';

  @override
  String get avodahLead => 'In practice:';

  @override
  String get showDigression => 'Show the digression';

  @override
  String get foldDigression => 'Fold the digression';

  @override
  String wordCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString words';
  }

  @override
  String get questionStudent => 'Q (asked by a student): ';

  @override
  String get questionTeacher => 'Q (the teacher\'s question): ';

  @override
  String get questionPlain => 'Q: ';

  @override
  String get caveatAll =>
      'Classes in sub-sections, series and under More aren\'t included.';

  @override
  String get caveatNested =>
      'Classes in sub-sections and series aren\'t included.';

  @override
  String get caveatMore => 'Classes under More aren\'t included.';

  @override
  String get downloadsNotStarted => 'Couldn\'t start the downloads';

  @override
  String get downloadNotStarted => 'Couldn\'t download this class';

  @override
  String megabytes(String size) {
    return '$size MB';
  }

  @override
  String playClassFrom(String ordinal, String time) {
    return 'Play class $ordinal from $time';
  }

  @override
  String get goals => 'Goals';

  @override
  String get noGoals => 'You don\'t have any goals yet';

  @override
  String get noGoalsDetail =>
      'Would you like to set one? Find something you want to learn, and tap “Set as goal”.';

  @override
  String get browseClasses => 'Browse classes';

  @override
  String get browseText => 'Browse the text';

  @override
  String get setAsGoal => 'Set as goal';

  @override
  String get yourGoal => 'Your goal';

  @override
  String get addToGoal => 'Add to a goal';

  @override
  String get setAGoal => 'Set a goal';

  @override
  String get goalName => 'Name';

  @override
  String get setGoal => 'Set goal';

  @override
  String get orAddToGoal => 'Or add to a goal you have';

  @override
  String classesDoneAlready(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You\'ve already heard $countString of these. They count as done.',
      one: 'You\'ve already heard 1 of these. It counts as done.',
    );
    return '$_temp0';
  }

  @override
  String chaptersDoneAlready(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString of these are already done.',
      one: '1 of these is already done.',
    );
    return '$_temp0';
  }

  @override
  String get bigGoal =>
      'That\'s a big one. You could also start with a part of it.';

  @override
  String get nothingForGoal => 'There is nothing here to set as a goal.';

  @override
  String get goalSet => 'Goal set';

  @override
  String addedToGoal(String name) {
    return 'Added to $name';
  }

  @override
  String alreadyInGoal(String name) {
    return 'Already in $name';
  }

  @override
  String get resumeGoal => 'Continue';

  @override
  String get startGoal => 'Start';

  @override
  String get listen => 'Listen';

  @override
  String nextInGoal(String title) {
    return 'Next: $title';
  }

  @override
  String timeLeft(String time) {
    return '$time left';
  }

  @override
  String classesDone(int done, int total) {
    final intl.NumberFormat doneNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String doneString = doneNumberFormat.format(done);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$totalString classes',
      one: '1 class',
    );
    return '$doneString of $_temp0';
  }

  @override
  String chaptersDone(int done, int total) {
    final intl.NumberFormat doneNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String doneString = doneNumberFormat.format(done);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$totalString chapters',
      one: '1 chapter',
    );
    return '$doneString of $_temp0';
  }

  @override
  String heardLately(String time) {
    return '$time heard in the last 7 days';
  }

  @override
  String chaptersLately(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString chapters',
      one: '1 chapter',
    );
    return '$_temp0 in the last 7 days';
  }

  @override
  String classesLeft(String time) {
    return 'About $time of classes left';
  }

  @override
  String classesLeftOn(String time, int count, int total) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'About $time of classes left, on $countString of $totalString chapters';
  }

  @override
  String goalFinished(String name) {
    return 'You finished $name!';
  }

  @override
  String finishedOn(String date) {
    return 'Finished $date';
  }

  @override
  String get finishedGoals => 'Finished';

  @override
  String get renameGoal => 'Rename';

  @override
  String get save => 'Save';

  @override
  String get deleteGoal => 'Delete goal';

  @override
  String get deleteGoalQuestion => 'Delete this goal?';

  @override
  String get deleteGoalDetail => 'What you marked or heard stays marked.';

  @override
  String get delete => 'Delete';

  @override
  String get goalGone => 'This goal was deleted';

  @override
  String get removeFromGoal => 'Remove from goal';

  @override
  String get doneUpToHere => 'Done up to here';

  @override
  String get markDone => 'Mark done';

  @override
  String get doneWord => 'Done';

  @override
  String get undo => 'Undo';

  @override
  String get markChapterDone => 'Mark chapter done';

  @override
  String doneInGoal(String progress, String name) {
    return '$progress in $name';
  }

  @override
  String get seeGoal => 'See goal';

  @override
  String get heardOnChapter =>
      'You\'ve heard the class on this chapter. Is it done?';

  @override
  String get noPreference => 'No preference';

  @override
  String onChapters(int count, int total) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'On $countString of $totalString chapters';
  }

  @override
  String get notAvailableAnyMore => 'No longer in the library';

  @override
  String get select => 'Select';

  @override
  String selectedCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString selected';
  }

  @override
  String get addToFavorites => 'Add to favorites';

  @override
  String get moreActions => 'More actions';

  @override
  String get account => 'Account';

  @override
  String get accountSignIn => 'Sign in';

  @override
  String get accountSignInDetail => 'Optional. Your goals on all your devices';

  @override
  String get accountSignInAgain => 'Sign in again';

  @override
  String get accountGoalsLine => 'These goals are saved on this device only.';

  @override
  String get accountGoalsLineDismiss => 'Don\'t show this again';

  @override
  String get accountHaveGoals => 'Have goals on another device? Sign in';

  @override
  String accountIntro(String app) {
    return '$app uses a Torah Learning Tools account. We\'ll email you a code. No password needed.';
  }

  @override
  String get accountOptional =>
      'Everything in the app also works without signing in.';

  @override
  String get accountEmail => 'Email address';

  @override
  String get accountEmailInvalid =>
      'Check the email address. It should look like name@example.com.';

  @override
  String accountDidYouMean(String email) {
    return 'Did you mean $email?';
  }

  @override
  String get accountSendCode => 'Email me a code';

  @override
  String get accountSending => 'Sending…';

  @override
  String get accountOffline =>
      'No connection. Connect to the internet and try again.';

  @override
  String accountWaitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Too many tries. Wait $count minutes.',
      one: 'Too many tries. Wait 1 minute.',
    );
    return '$_temp0';
  }

  @override
  String get accountSendFailed =>
      'We couldn\'t send the email. Try again in a few minutes.';

  @override
  String get accountError => 'Something went wrong. Try again.';

  @override
  String get accountCheckEmail => 'Check your email';

  @override
  String get accountCodeSentTo => 'We sent a 6-digit code to:';

  @override
  String get accountChangeEmail => 'Change email';

  @override
  String get accountCode => '6-digit code';

  @override
  String get accountCodeHelp =>
      'You can read the email on any device, and type the code here. If it isn\'t there, look in spam.';

  @override
  String get accountCodeHelpLink =>
      'Tap the button in the email on this device, or type the code here. If the email isn\'t there, look in spam.';

  @override
  String get accountLinkQuestion => 'Sign in on this device?';

  @override
  String get accountLinkSwitch =>
      'You\'re signed in as another address. This will sign that account out:';

  @override
  String get accountLinkDead =>
      'This link has expired or was already used. Use the newest email, or get a new code.';

  @override
  String get accountSigningIn => 'Signing in…';

  @override
  String get accountContinue => 'Continue';

  @override
  String get accountChecking => 'Checking…';

  @override
  String accountCodeWrong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'That code isn\'t right. $count tries left.',
      one: 'That code isn\'t right. 1 try left.',
    );
    return '$_temp0';
  }

  @override
  String get accountCodeLocked =>
      'Too many wrong codes. Get a new one to go on.';

  @override
  String get accountCodeExpired =>
      'This code has expired. Get a new one to go on.';

  @override
  String get accountSendAgain => 'Send it again';

  @override
  String accountSendAgainIn(int seconds) {
    return 'Send it again (in $seconds s)';
  }

  @override
  String get accountSendNewCode => 'Send a new code';

  @override
  String get accountSentAgain => 'Sent again. The code in either email works.';

  @override
  String accountSignedInAs(String email) {
    return 'Signed in as $email';
  }

  @override
  String get accountAddQuestion =>
      'Add what\'s on this device to your account?';

  @override
  String get accountAddDetail =>
      'If this is someone else\'s, choose “Not now”. Once added, it can\'t be separated again.\n\nIf you choose “Not now”, it stays on this device but is hidden until you sign out. You can add it later from the Account page.';

  @override
  String accountAddCounts(String items) {
    return 'On this device: $items';
  }

  @override
  String accountCountGoals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count goals',
      one: '1 goal',
    );
    return '$_temp0';
  }

  @override
  String accountCountDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count marked done',
      one: '1 marked done',
    );
    return '$_temp0';
  }

  @override
  String accountCountFavorites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count favorites',
      one: '1 favorite',
    );
    return '$_temp0';
  }

  @override
  String get accountCountListening => 'listening history';

  @override
  String get accountAdd => 'Add to my account';

  @override
  String get accountNotNow => 'Not now';

  @override
  String get accountAddDeviceData => 'Add what\'s saved on this device';

  @override
  String get accountSameEverywhere =>
      'A Torah Learning Tools account. It also works in Chassidus Archive, Emunas and Shaar HaYichud. Each app keeps its own goals.';

  @override
  String accountSynced(String when) {
    return 'Synced: $when';
  }

  @override
  String get accountSyncing => 'Syncing…';

  @override
  String get accountSyncOffline =>
      'No connection. Changes are kept here and sync later.';

  @override
  String get accountSyncFailed =>
      'Couldn\'t sync. Changes are kept here, and the app will try again.';

  @override
  String get accountSyncNow => 'Sync now';

  @override
  String get accountSessionEnded =>
      'This device was signed out. What you have here still works, but doesn\'t sync.';

  @override
  String get accountWhatSyncs =>
      'Synced: goals, what you marked done, favorites, recently played, your place in each class, and listening choices.';

  @override
  String get accountWhatDoesnt =>
      'On this device only: downloads, start screen, app language and appearance.';

  @override
  String get accountPasskeys => 'Passkeys';

  @override
  String accountPasskeyAddedOn(String date) {
    return 'Added $date';
  }

  @override
  String get accountPasskeyRemoveQuestion => 'Remove this passkey?';

  @override
  String get accountPasskeyRemoveDetail =>
      'It won\'t sign you in any more. Your device may still list it until you delete it in the device\'s password settings. You can still sign in with your email.';

  @override
  String get accountDevices => 'Signed-in devices';

  @override
  String get accountThisDevice => 'This device';

  @override
  String accountLastUsed(String when) {
    return 'Last used: $when';
  }

  @override
  String accountDeviceSignOutQuestion(String device) {
    return 'Sign out $device?';
  }

  @override
  String get accountDeviceSignOutDetail =>
      'It will stop syncing. What is already on it stays there until someone signs out on it.';

  @override
  String get accountSignOut => 'Sign out';

  @override
  String get accountSigningOut => 'Signing out…';

  @override
  String get accountDeviceSignOut => 'Sign out';

  @override
  String get accountOnWeb => 'Web';

  @override
  String get accountOnAndroid => 'Android';

  @override
  String get accountOnApple => 'iPhone or iPad';

  @override
  String get accountSignOutQuestion => 'Sign out?';

  @override
  String get accountSignOutDetail =>
      'Your goals and other saved data will be removed from this device. They stay in your account, and come back when you sign in. Downloads stay here.';

  @override
  String get accountSignOutUnsynced =>
      'Some changes may not have synced yet. They\'ll be kept hidden on this device, and sync when you sign in here again. Downloads stay here.';

  @override
  String get accountDelete => 'Delete account';

  @override
  String get accountDeleteDetail =>
      'This deletes your Torah Learning Tools account and everything saved in it, from Chassidus Archive, Emunas and Shaar HaYichud. It can\'t be undone. Devices that are signed in stop syncing; what is already on them stays until it is removed there.';

  @override
  String get accountDeleteKeep =>
      'Keep this app\'s goals and other saved data on this device';

  @override
  String get accountDeleteSendCode => 'Email me a code to delete it';

  @override
  String get accountDeleteFinal => 'Delete your account for good?';

  @override
  String get accountDeleted => 'Your account was deleted';

  @override
  String get accountPasskeysDetail =>
      'They sign you in without a code: in our apps, and on accounts.torahlearningtools.com.';

  @override
  String get accountUsePasskey => 'Use fingerprint, face or screen lock';

  @override
  String get accountPasskeyAdd => 'Sign in without a code';

  @override
  String get accountPasskeyExplain =>
      'Next time, unlock your device to sign in, with no email. This is called a passkey. Your fingerprint and face stay on the device; we never get them.';

  @override
  String get accountPasskeyShared =>
      'Anyone who can unlock this device will be able to sign in to your account. Add one only on a device that is yours.';

  @override
  String get accountPasskeyAdded => 'Passkey added';

  @override
  String get accountPasskeyNone =>
      'No passkey for your account was found here. Sign in with your email instead.';

  @override
  String get accountPasskeyExists =>
      'This device already has a passkey for your account.';

  @override
  String get accountPasskeyFailed =>
      'The passkey didn\'t work. You can still sign in with your email.';

  @override
  String get sleepTimer => 'Sleep timer';

  @override
  String get sleepTimerDetail => 'Playback pauses by itself';

  @override
  String get sleepAtClassEnd => 'End of this class';

  @override
  String sleepAfterMinutes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String sleepAddMinutes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $countString minutes',
      one: 'Add 1 minute',
    );
    return '$_temp0';
  }

  @override
  String get sleepTimerOff => 'Turn off timer';

  @override
  String sleepTimerLeft(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Sleep timer: $countString min left';
  }

  @override
  String get sleepTimerAtClassEnd => 'Sleep timer: end of this class';

  @override
  String get search => 'Search';

  @override
  String get clear => 'Clear';

  @override
  String get searchBox => 'Search or ask a question';

  @override
  String get searchIntro => 'Search inside the classes';

  @override
  String get searchHint =>
      'Type a teacher, a sefer, a title, or a question in your own words, in English, Hebrew or Yiddish. Tap a result to hear that part of the class.';

  @override
  String get searchTry => 'Try asking';

  @override
  String get searchExampleJoy => 'How can I be happy when things are hard?';

  @override
  String get searchExampleWorld => 'Why did Hashem create the world?';

  @override
  String get searchExampleDavening =>
      'What should I think about before davening?';

  @override
  String get searchAnswerIntro =>
      'AI can also write you an answer from the classes. Ask a question, then tap “Answer with AI”.';

  @override
  String get searchAnswerIntroSignIn =>
      'Once you’re signed in, AI can also write you an answer from the classes.';

  @override
  String searchCovered(int count, int all, int percent) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat allNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String allString = allNumberFormat.format(all);

    return 'Searches inside $countString of $allString classes so far ($percent%), and finds the rest by title.';
  }

  @override
  String get searchCoverGrows =>
      'Each class has to be prepared before it can be searched inside. We add more every week, and it will take a few months until all of them are in.';

  @override
  String get searchByTitle => 'By title';

  @override
  String searchedFor(String text) {
    return 'Searched for: $text';
  }

  @override
  String get searchInside => 'Inside the classes';

  @override
  String get searchByAi =>
      'Nearest in meaning first. Found by AI, from notes written by AI: expect mistakes. The class itself is the source.';

  @override
  String get searchNoConnection =>
      'Searching inside the classes needs an internet connection.';

  @override
  String get searchNothingInside => 'Nothing close to this inside the classes.';

  @override
  String searchAllClasses(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'All $countString classes';
  }

  @override
  String searchAllMoments(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'All $countString places';
  }

  @override
  String get answerAsk => 'Answer with AI';

  @override
  String get answerSignIn => 'Sign in for an answer with AI';

  @override
  String get answerBusy => 'Reading the classes…';

  @override
  String get answerNote =>
      'Written by AI from the AI notes on these classes. Expect mistakes: tap a number to hear the class itself. For a question of practice, ask a rav.';

  @override
  String get answerSent =>
      'Your question is sent to Claude, Anthropic’s AI, with nothing that says who you are.';

  @override
  String answerOff(String address) {
    return 'Notice anything off, or something that shouldn’t be here? Report it and we’ll look into it, or write to $address.';
  }

  @override
  String get answerReport => 'Report this answer';

  @override
  String get answerReported =>
      'Reported. Thank you. This answer won’t be given to anyone else. Your own copy stays until you delete it or its 30 days are up.';

  @override
  String get answerAgain => 'Ask again';

  @override
  String get answerSaved =>
      'The question and its answer are saved for you for 30 days. You can delete them at any time.';

  @override
  String answerFrom(String date, String until) {
    return 'Your saved answer from $date. Kept until $until.';
  }

  @override
  String get historyTitle => 'Your recent questions';

  @override
  String get historyKept =>
      'Each answer is kept for 30 days from when you asked.';

  @override
  String historyAll(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'All $countString questions';
  }

  @override
  String historyDelete(String question) {
    return 'Delete the question: $question';
  }

  @override
  String get historyDeleteQuestion => 'Delete this question and its answer?';

  @override
  String get historyDeleteAllQuestion =>
      'Delete all your questions and their answers?';

  @override
  String get historyDeleteDetail =>
      'They will be gone from the site and from the app.';

  @override
  String get historyDeleted => 'Deleted.';

  @override
  String get historyDeleteFailed => 'Not deleted. Try again in a moment.';

  @override
  String answerFromPublic(String date) {
    return 'Your saved answer from $date. Kept while it’s public.';
  }

  @override
  String get answerPublicTag => 'Public';

  @override
  String get answerReportedLink => 'Its public link no longer works.';

  @override
  String get historyPublicKept => 'Public ones stay until you take them down.';

  @override
  String get historyDeleteLinks =>
      'Public links to them will stop working too.';

  @override
  String get share => 'Share';

  @override
  String get linkCopied => 'Copied, with its link.';

  @override
  String get openOnWebsite => 'Open on the website';

  @override
  String get classNotHere =>
      'This class isn’t in the app. It may have been added to the website since the app was last updated.';

  @override
  String get shareAnswer => 'Share this answer';

  @override
  String historyShare(String question) {
    return 'Share the answer to: $question';
  }

  @override
  String get sharePublic => 'Public: anyone with the link can see it.';

  @override
  String get shareQuestion => 'Make this answer public?';

  @override
  String get shareDetail =>
      'Anyone with the link will see your question, the answer and its classes, without your name. It stays up until you take it down.';

  @override
  String get sharePrivate =>
      'If the question says something private, don’t share it.';

  @override
  String get shareCreate => 'Create link';

  @override
  String get shareFailed => 'The link wasn’t made. Try again in a moment.';

  @override
  String get shareReady => 'Your link is ready';

  @override
  String get shareCopy => 'Copy link';

  @override
  String get shareCopied => 'Copied.';

  @override
  String get shareTakeDown => 'Take down';

  @override
  String get shareTakeDownQuestion => 'Take down this answer?';

  @override
  String get shareTakeDownDetail =>
      'The link will stop working for everyone you sent it to. Your own copy stays for 30 days from when you asked.';

  @override
  String get shareTakeDownFailed => 'Not taken down. Try again in a moment.';

  @override
  String get answerReportFailed =>
      'The report didn’t go through. Try again in a moment.';

  @override
  String get answerNone =>
      'Nothing in the classes is close enough to answer this from.';

  @override
  String get answerShort => 'Ask in a few words more.';

  @override
  String get answerFailed => 'No answer came. Try again in a moment.';

  @override
  String get answerDayUsedUp =>
      'Today’s AI answers are used up. Each one costs us money, so there is a small daily budget for everyone together.';

  @override
  String get answerMonthUsedUp =>
      'This month’s AI answers are used up. Each one costs us money, so there is a small monthly budget for everyone together.';

  @override
  String get answerYourDayUsedUp =>
      'You have used all your AI answers for today.';

  @override
  String get answerYourMonthUsedUp =>
      'You have used all your AI answers for this month.';

  @override
  String answerBack(String when) {
    return 'There will be more from $when. Until then, search works as always.';
  }

  @override
  String get answerOwnAi =>
      'You can also ask in your own AI, such as Claude or ChatGPT, and it will look inside these classes for you.';

  @override
  String answerOwnAiHow(String address) {
    return 'How to connect it: $address';
  }

  @override
  String answerLeft(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString left today',
      one: '1 left today',
    );
    return '$_temp0';
  }

  @override
  String answerSource(int number, String time) {
    return 'Source $number, play from $time';
  }

  @override
  String get dataOnce =>
      'A one-time internet connection is needed to download the texts and the catalog. After that, internet is only needed for classes you haven\'t downloaded.';

  @override
  String get dataDownloading => 'Downloading the texts and the catalog…';

  @override
  String get dataOffline =>
      'There is no internet connection. The download will start by itself when there is.';

  @override
  String get dataServer =>
      'The download isn\'t working right now. It will be tried again by itself.';

  @override
  String get dataNoRoom =>
      'There isn\'t enough room on this device. The download will go on when there is.';

  @override
  String get dataOldApp =>
      'This version of the app is too old to get its texts. Please update the app.';

  @override
  String get dataTryNow => 'Try now';

  @override
  String get dataKept => 'What you saved is still here.';

  @override
  String dataRest(String percent) {
    return 'Downloading the rest of the texts and notes: $percent';
  }

  @override
  String get dataRestOffline =>
      'The rest of the texts and notes will download when there is internet.';

  @override
  String get dataRestStopped =>
      'The rest of the texts and notes will download later.';

  @override
  String get playlistMake => 'Make a playlist';

  @override
  String get playlistMakeHow =>
      'AI picks parts of classes on this for you to hear, one after another. What you typed is sent to Claude, Anthropic’s AI, with nothing that says who you are.';

  @override
  String get playlistSignIn => 'Sign in to make a playlist';

  @override
  String playlistIn(String languages) {
    return 'Playlist in $languages';
  }

  @override
  String twoLanguages(String first, String second) {
    return '$first and $second';
  }

  @override
  String get playlistOpen => 'Your playlists on this';

  @override
  String playlistNone(String languages) {
    return 'Nothing was found on this in $languages so far. More classes can be searched inside every week, so there may be something later.';
  }

  @override
  String playlistUsedUp(String languages) {
    return 'You have had everything found on this in $languages so far';
  }

  @override
  String get playlistUsedUpWhy =>
      'More classes can be searched inside every week, so there may be more later.';

  @override
  String playlistAddLanguage(String language) {
    return 'Add classes in $language';
  }

  @override
  String get playlistFirstAgain => 'Play the first playlist again';

  @override
  String get playlistAnother => 'Make another';

  @override
  String playlistGoOn(int number) {
    return 'Go on, part $number';
  }

  @override
  String playlistParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parts',
      one: '1 part',
    );
    return '$_temp0';
  }

  @override
  String get playlistNote =>
      'AI chose these parts and wrote their titles from its notes. It can be mistaken: the class itself is the authority.';

  @override
  String playlistMoreFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'About $count more playlists’ worth found so far.',
      one: 'About one more playlist’s worth found so far.',
      zero: 'Nothing more was found on this so far.',
    );
    return '$_temp0';
  }

  @override
  String get playlistOthers => 'Your playlists on this topic';

  @override
  String playlistNumber(int number) {
    return 'Playlist $number';
  }

  @override
  String get playlistHeard => 'Heard';

  @override
  String get playlistPartHeard => 'Heard';

  @override
  String playlistPartOf(int number, int count) {
    return 'part $number of $count';
  }

  @override
  String get playlistOpenClass => 'Open the whole class';

  @override
  String get playlistKeepListening => 'Keep listening to this class';

  @override
  String playlistBack(String topic, int number) {
    return 'Back to $topic, part $number';
  }

  @override
  String get playlistNextPart => 'Next part';

  @override
  String get playlistPreviousPart => 'Previous part';

  @override
  String get playlistsTitle => 'Your playlists';

  @override
  String playlistsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count playlists',
      one: '1 playlist',
    );
    return '$_temp0';
  }

  @override
  String get playlistsFailed => 'Your playlists didn’t load.';

  @override
  String get playlistTopicParsha => 'This week’s parsha';

  @override
  String get playlistTopicJoy => 'Joy';

  @override
  String get playlistTopicDavening => 'Davening';

  @override
  String get playlistTopicTrust => 'Trust in Hashem';

  @override
  String get playlistTopicHumility => 'Humility';

  @override
  String get playlistDelete => 'Delete this playlist';

  @override
  String get playlistDeleteTopic => 'Delete all on this topic';

  @override
  String get playlistDeleteQuestion => 'Delete this playlist?';

  @override
  String get playlistDeleteTopicQuestion =>
      'Delete all your playlists on this topic?';

  @override
  String get playlistDeleteDetail =>
      'They will be gone from your account on every device, and a public link to them will stop working.';

  @override
  String get playlistExport => 'Export as a file';

  @override
  String get playlistShare => 'Share this playlist';

  @override
  String get playlistShareQuestion => 'Make this playlist public?';

  @override
  String get playlistShareDetail =>
      'Anyone with the link will see the topic and its parts and can play them, without your name. It stays up until you take it down.';

  @override
  String get playlistSharePrivate =>
      'If the topic says something private, don’t share it.';

  @override
  String get playlistPublic => 'Public: anyone with the link can play it.';

  @override
  String get playlistTakeDownQuestion => 'Take this playlist down?';

  @override
  String get playlistTakeDownDetail =>
      'The link will stop working for everyone who has it. The playlist stays yours.';

  @override
  String get playlistReport => 'Report this playlist';

  @override
  String get playlistReported => 'Reported. Thank you. We’ll look into it.';

  @override
  String get playlistRefused =>
      'A playlist can’t be made on this. Try a topic, such as joy or trust in Hashem.';

  @override
  String get playlistHelp =>
      'If you may be in danger, being hurt, or thinking of ending your life, please get help now: from emergency services, and from someone you trust. For thoughts of suicide call 988 in the US and Canada, or ERAN, 1201, in Israel. You don’t have to be alone with this.';

  @override
  String get playlistFailed =>
      'The playlist wasn’t made. You can try again in a moment.';

  @override
  String playlistBudgetUsedUp(String when) {
    return 'Our small budget for AI is used up for now. There can be new topics again from $when. The playlists you have still play.';
  }

  @override
  String playlistYoursUsedUp(String when) {
    return 'You have made all your new topics for now. There can be more from $when.';
  }

  @override
  String get playlistsTab => 'Playlists';

  @override
  String get playlistWithAi => 'Make one with AI';

  @override
  String get playlistWithAiHow =>
      'Name a topic, and AI picks parts of classes on it.';

  @override
  String get playlistNeedsAccount => 'You need to sign in for this.';

  @override
  String get playlistOwn => 'Make your own';

  @override
  String get playlistOwnHow => 'Pick the classes yourself.';

  @override
  String get playlistsWithAi => 'Made with AI';

  @override
  String playlistsAllOf(int count) {
    return 'Show all $count';
  }

  @override
  String get playlistsOnDevice => 'Kept on this device.';

  @override
  String get playlistAiTitle => 'Make a playlist with AI';

  @override
  String get playlistAbout => 'What would you like to hear about?';

  @override
  String get playlistWaiting =>
      'Choosing parts. This can take a minute, and you can leave this page meanwhile.';

  @override
  String playlistBusyOn(String topic) {
    return 'Choosing parts on $topic…';
  }

  @override
  String playlistReady(String topic) {
    return 'Your playlist on $topic is ready';
  }

  @override
  String get playlistAnotherHow =>
      'Other parts on the same topic. This playlist stays.';

  @override
  String get playlistSave => 'Save to your playlists';

  @override
  String get playlistSaved => 'Saved to your playlists';

  @override
  String get playlistIsSaved => 'In your playlists';

  @override
  String get playlistFromSearch => 'Turn this into a playlist';

  @override
  String get playlistAddTo => 'Add to playlist';

  @override
  String get playlistNew => 'New playlist';

  @override
  String get playlistCreate => 'Create';

  @override
  String playlistAdded(String name) {
    return 'Added to $name';
  }

  @override
  String playlistAlready(String name) {
    return 'Already in $name';
  }

  @override
  String playlistTooMany(int count) {
    return 'These are $count classes, too many to add at once. Choose a smaller part.';
  }

  @override
  String get playlistNothingToAdd => 'There are no classes here to add.';

  @override
  String get playlistAddClasses => 'Add classes';

  @override
  String get playlistOwnEmpty =>
      'Nothing is here yet. Open a class, or any page of classes, and tap “Add to playlist”.';

  @override
  String playlistGoOnAt(int number, int count) {
    return 'Go on, $number of $count';
  }

  @override
  String playlistPlace(int number, int count) {
    return '$number of $count';
  }

  @override
  String get playlistEdit => 'Edit';

  @override
  String get playlistEditDone => 'Done';

  @override
  String get playlistMove => 'Move';

  @override
  String get playlistRemoved => 'Removed';

  @override
  String get playlistOwnDeleteDetail =>
      'The classes themselves stay in the library.';

  @override
  String get playlistGone => 'This playlist was deleted';

  @override
  String get playlistNotHere => 'This class isn’t in the app.';

  @override
  String get playlistWaitingHere => 'Choosing parts. This can take a minute.';

  @override
  String get playlistFromSearchHow =>
      'AI picks parts of classes on this, to hear one after another. What you typed is sent to Claude, Anthropic’s AI.';

  @override
  String get goalWithAi => 'Make a goal with AI';

  @override
  String get goalAiHow => 'Complete classes, in the order to learn them.';

  @override
  String get goalAiAbout => 'What do you want to learn about?';

  @override
  String get goalAiLevel => 'What kind of classes?';

  @override
  String get goalAiBeginning => 'Explained from the beginning';

  @override
  String get goalAiSome => 'For those who know some Chassidus';

  @override
  String get goalAiDepth => 'In depth';

  @override
  String get goalAiIn => 'Classes in';

  @override
  String get goalAiFind => 'Find classes';

  @override
  String get goalAiSignIn => 'Sign in to find classes';

  @override
  String get goalAiSent =>
      'AI picks the classes. What you typed is sent to Claude, Anthropic’s AI, with nothing that says who you are.';

  @override
  String get goalAiWaiting =>
      'Looking for classes. This can take a minute, and you can leave this page meanwhile.';

  @override
  String goalAiReady(String topic) {
    return 'Classes on $topic are ready to look over';
  }

  @override
  String get goalAiNote =>
      'AI chose these classes and wrote the lines about them. It can be mistaken. Untick any you don’t want.';

  @override
  String get goalAiChose => 'AI chose these classes.';

  @override
  String goalAiFew(int count, String languages) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Only $count classes were found on this in $languages.',
      one: 'Only 1 class was found on this in $languages.',
    );
    return '$_temp0 Not all classes can be searched inside yet.';
  }

  @override
  String goalAiNone(String languages) {
    return 'No classes were found on this in $languages. Not all classes can be searched inside yet.';
  }

  @override
  String goalAiAlso(String language) {
    return 'Also look in $language';
  }

  @override
  String get goalAiHarder => 'Look for harder classes';

  @override
  String get goalAiEasier => 'Look for easier classes';

  @override
  String get goalAiChange => 'Change what I asked';

  @override
  String get goalAiReport => 'Report these classes';

  @override
  String get goalAiRefused =>
      'A goal can’t be made on this. Try a topic, such as joy or trust in Hashem.';

  @override
  String get goalAiFailed =>
      'No classes were chosen. You can try again in a moment.';

  @override
  String goalAiBudgetUsedUp(String when) {
    return 'Our small budget for AI is used up for now. You can try again from $when. You can also set a goal from any page of classes.';
  }

  @override
  String goalAiYoursUsedUp(String when) {
    return 'You have used your AI goals for now. There can be more from $when. You can also set a goal from any page of classes.';
  }

  @override
  String goalItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String goalItemsDone(int done, int total) {
    return '$done of $total done';
  }
}
