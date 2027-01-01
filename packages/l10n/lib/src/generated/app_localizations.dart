import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_he.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('he'),
  ];

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @back10.
  ///
  /// In en, this message translates to:
  /// **'Back 10s'**
  String get back10;

  /// No description provided for @forward10.
  ///
  /// In en, this message translates to:
  /// **'Forward 10s'**
  String get forward10;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @classes.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get classes;

  /// No description provided for @text.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get text;

  /// No description provided for @library.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get library;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @downloads.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get downloads;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @contents.
  ///
  /// In en, this message translates to:
  /// **'Contents'**
  String get contents;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @downloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get downloaded;

  /// No description provided for @downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading'**
  String get downloading;

  /// No description provided for @wifiOnly.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi only'**
  String get wifiOnly;

  /// No description provided for @automaticDownloads.
  ///
  /// In en, this message translates to:
  /// **'Automatic downloads'**
  String get automaticDownloads;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get appLanguage;

  /// No description provided for @deviceLanguage.
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get deviceLanguage;

  /// No description provided for @classLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages of the classes'**
  String get classLanguages;

  /// No description provided for @classesOnlyIn.
  ///
  /// In en, this message translates to:
  /// **'Classes in {languages} only'**
  String classesOnlyIn(String languages);

  /// No description provided for @languageStaysOn.
  ///
  /// In en, this message translates to:
  /// **'At least one stays on.'**
  String get languageStaysOn;

  /// No description provided for @noLanguageShown.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 class with no language always shows.} other{{count} classes with no language, such as niggunim, always show.}}'**
  String noLanguageShown(int count);

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageHebrew.
  ///
  /// In en, this message translates to:
  /// **'Hebrew'**
  String get languageHebrew;

  /// No description provided for @languageYiddish.
  ///
  /// In en, this message translates to:
  /// **'Yiddish'**
  String get languageYiddish;

  /// No description provided for @listening.
  ///
  /// In en, this message translates to:
  /// **'Listening'**
  String get listening;

  /// No description provided for @browse.
  ///
  /// In en, this message translates to:
  /// **'Browse'**
  String get browse;

  /// No description provided for @autoplay.
  ///
  /// In en, this message translates to:
  /// **'Autoplay'**
  String get autoplay;

  /// No description provided for @autoplayDetail.
  ///
  /// In en, this message translates to:
  /// **'Play the next class when one ends'**
  String get autoplayDetail;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutes(int minutes);

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String hours(int hours);

  /// No description provided for @hoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String hoursMinutes(int hours, int minutes);

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m'**
  String minutesShort(int minutes);

  /// No description provided for @hoursShort.
  ///
  /// In en, this message translates to:
  /// **'{hours}h'**
  String hoursShort(int hours);

  /// No description provided for @hoursMinutesShort.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String hoursMinutesShort(int hours, int minutes);

  /// No description provided for @classCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 class} other{{count} classes}}'**
  String classCount(int count);

  /// No description provided for @noClasses.
  ///
  /// In en, this message translates to:
  /// **'no classes'**
  String get noClasses;

  /// No description provided for @chapterCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 chapter} other{{count} chapters}}'**
  String chapterCount(int count);

  /// No description provided for @partCount.
  ///
  /// In en, this message translates to:
  /// **'{count} parts'**
  String partCount(int count);

  /// No description provided for @partCountMore.
  ///
  /// In en, this message translates to:
  /// **'{parts} · {more} more'**
  String partCountMore(String parts, int more);

  /// No description provided for @loadingCompletion.
  ///
  /// In en, this message translates to:
  /// **'Loading completion state'**
  String get loadingCompletion;

  /// No description provided for @markIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Mark incomplete'**
  String get markIncomplete;

  /// No description provided for @markComplete.
  ///
  /// In en, this message translates to:
  /// **'Mark complete'**
  String get markComplete;

  /// No description provided for @resources.
  ///
  /// In en, this message translates to:
  /// **'Resources'**
  String get resources;

  /// No description provided for @autoDownloadIntro.
  ///
  /// In en, this message translates to:
  /// **'Classes you listen to, and the ones after them, are saved on this device so they play without a connection. They don\'t appear in your downloads, and older ones are removed to make room.'**
  String get autoDownloadIntro;

  /// No description provided for @autoDownloadDetail.
  ///
  /// In en, this message translates to:
  /// **'After 25 seconds of a class, save it and the next ones'**
  String get autoDownloadDetail;

  /// No description provided for @downloadAhead.
  ///
  /// In en, this message translates to:
  /// **'Download ahead'**
  String get downloadAhead;

  /// No description provided for @downloadAheadValue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Only the class you\'re playing} =1{1 class after the one you\'re playing} other{{count} classes after the one you\'re playing}}'**
  String downloadAheadValue(int count);

  /// No description provided for @keepUpTo.
  ///
  /// In en, this message translates to:
  /// **'Keep up to'**
  String get keepUpTo;

  /// No description provided for @keepUpToValue.
  ///
  /// In en, this message translates to:
  /// **'{count} classes; the oldest go first'**
  String keepUpToValue(int count);

  /// No description provided for @wifiOnlyDetail.
  ///
  /// In en, this message translates to:
  /// **'Wait for Wi-Fi before downloading automatically'**
  String get wifiOnlyDetail;

  /// No description provided for @removeAutoDownloads.
  ///
  /// In en, this message translates to:
  /// **'Remove automatic downloads ({count})'**
  String removeAutoDownloads(int count);

  /// No description provided for @ownDownloadsKept.
  ///
  /// In en, this message translates to:
  /// **'Classes you download yourself are never removed automatically.'**
  String get ownDownloadsKept;

  /// No description provided for @recentlyPlayed.
  ///
  /// In en, this message translates to:
  /// **'Recently Played'**
  String get recentlyPlayed;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @noFavorites.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet'**
  String get noFavorites;

  /// No description provided for @noFavoritesDetail.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart icon on a lecture or series to save it here.'**
  String get noFavoritesDetail;

  /// No description provided for @exploreLibrary.
  ///
  /// In en, this message translates to:
  /// **'Explore Library'**
  String get exploreLibrary;

  /// No description provided for @noContent.
  ///
  /// In en, this message translates to:
  /// **'No content available'**
  String get noContent;

  /// No description provided for @noRecents.
  ///
  /// In en, this message translates to:
  /// **'No recent lectures'**
  String get noRecents;

  /// No description provided for @noRecentsDetail.
  ///
  /// In en, this message translates to:
  /// **'Lectures you play will appear here.'**
  String get noRecentsDetail;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}m ago'**
  String minutesAgo(int count);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}h ago'**
  String hoursAgo(int count);

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}d ago'**
  String daysAgo(int count);

  /// No description provided for @weeksAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}w ago'**
  String weeksAgo(int count);

  /// No description provided for @backToNowPlaying.
  ///
  /// In en, this message translates to:
  /// **'Back to now playing'**
  String get backToNowPlaying;

  /// No description provided for @nowPlaying.
  ///
  /// In en, this message translates to:
  /// **'Now playing'**
  String get nowPlaying;

  /// No description provided for @moreItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{label}, 1 item} other{{label}, {count} items}}'**
  String moreItems(String label, int count);

  /// No description provided for @extraNotice.
  ///
  /// In en, this message translates to:
  /// **'This is listed under More: it\'s kept available but isn\'t part of the main list.'**
  String get extraNotice;

  /// No description provided for @somethingWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWrong;

  /// No description provided for @downloadItem.
  ///
  /// In en, this message translates to:
  /// **'Download {title}'**
  String downloadItem(String title);

  /// No description provided for @cancelDownloadItem.
  ///
  /// In en, this message translates to:
  /// **'Cancel download {title} ({percent}%)'**
  String cancelDownloadItem(String title, int percent);

  /// No description provided for @cancelDownloadPercent.
  ///
  /// In en, this message translates to:
  /// **'Cancel download ({percent}%)'**
  String cancelDownloadPercent(int percent);

  /// No description provided for @downloadedItem.
  ///
  /// In en, this message translates to:
  /// **'Downloaded {title}'**
  String downloadedItem(String title);

  /// No description provided for @removeDownload.
  ///
  /// In en, this message translates to:
  /// **'Remove download'**
  String get removeDownload;

  /// No description provided for @cancelDownload.
  ///
  /// In en, this message translates to:
  /// **'Cancel download'**
  String get cancelDownload;

  /// No description provided for @nowTopic.
  ///
  /// In en, this message translates to:
  /// **'Now: {topic}'**
  String nowTopic(String topic);

  /// No description provided for @topics.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get topics;

  /// No description provided for @playbackSpeed.
  ///
  /// In en, this message translates to:
  /// **'Playback speed'**
  String get playbackSpeed;

  /// No description provided for @downloadNext.
  ///
  /// In en, this message translates to:
  /// **'Download next {count}'**
  String downloadNext(int count);

  /// No description provided for @downloadAll.
  ///
  /// In en, this message translates to:
  /// **'Download all'**
  String get downloadAll;

  /// No description provided for @downloadMore.
  ///
  /// In en, this message translates to:
  /// **'Download {count} more'**
  String downloadMore(int count);

  /// No description provided for @downloadingOf.
  ///
  /// In en, this message translates to:
  /// **'Downloading… {done} of {total} downloaded'**
  String downloadingOf(int done, int total);

  /// No description provided for @allDownloaded.
  ///
  /// In en, this message translates to:
  /// **'All {total} downloaded'**
  String allDownloaded(int total);

  /// No description provided for @downloadedOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} downloaded'**
  String downloadedOf(int done, int total);

  /// No description provided for @aboutLength.
  ///
  /// In en, this message translates to:
  /// **'About {length}'**
  String aboutLength(String length);

  /// No description provided for @removeAllCount.
  ///
  /// In en, this message translates to:
  /// **'Remove all {total}'**
  String removeAllCount(int total);

  /// No description provided for @pageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page Not Found'**
  String get pageNotFound;

  /// No description provided for @offState.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get offState;

  /// No description provided for @onState.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get onState;

  /// No description provided for @aheadCount.
  ///
  /// In en, this message translates to:
  /// **'{count} ahead'**
  String aheadCount(int count);

  /// No description provided for @keepsUpTo.
  ///
  /// In en, this message translates to:
  /// **'keeps up to {count}'**
  String keepsUpTo(int count);

  /// No description provided for @removeFromFavorites.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get removeFromFavorites;

  /// No description provided for @removeFromRecents.
  ///
  /// In en, this message translates to:
  /// **'Remove from recents'**
  String get removeFromRecents;

  /// No description provided for @classesInSeries.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 class in this series} other{{count} classes in this series}}'**
  String classesInSeries(int count);

  /// No description provided for @classesListedHere.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 class listed here} other{{count} classes listed here}}'**
  String classesListedHere(int count);

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String error(String error);

  /// No description provided for @downloadLocation.
  ///
  /// In en, this message translates to:
  /// **'Download location'**
  String get downloadLocation;

  /// No description provided for @appStorage.
  ///
  /// In en, this message translates to:
  /// **'App storage (default)'**
  String get appStorage;

  /// No description provided for @pickedFolder.
  ///
  /// In en, this message translates to:
  /// **'Picked folder'**
  String get pickedFolder;

  /// No description provided for @pickFolderDetail.
  ///
  /// In en, this message translates to:
  /// **'Pick a folder to see downloads in your files app. Changes apply to future downloads only.'**
  String get pickFolderDetail;

  /// No description provided for @futureDownloadsOnly.
  ///
  /// In en, this message translates to:
  /// **'Changes apply to future downloads only.'**
  String get futureDownloadsOnly;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @useAppStorage.
  ///
  /// In en, this message translates to:
  /// **'Use app storage'**
  String get useAppStorage;

  /// No description provided for @downloadingCount.
  ///
  /// In en, this message translates to:
  /// **'Downloading ({count})'**
  String downloadingCount(int count);

  /// No description provided for @cancelAll.
  ///
  /// In en, this message translates to:
  /// **'Cancel all'**
  String get cancelAll;

  /// No description provided for @noDownloads.
  ///
  /// In en, this message translates to:
  /// **'No downloads yet.'**
  String get noDownloads;

  /// No description provided for @deleteAll.
  ///
  /// In en, this message translates to:
  /// **'Delete all'**
  String get deleteAll;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy: {address}'**
  String privacyPolicy(String address);

  /// No description provided for @feedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get feedbackTitle;

  /// No description provided for @feedbackDetail.
  ///
  /// In en, this message translates to:
  /// **'An idea, a mistake, something that doesn’t work: we’d like to hear it.'**
  String get feedbackDetail;

  /// No description provided for @feedbackWrite.
  ///
  /// In en, this message translates to:
  /// **'Write to {address}'**
  String feedbackWrite(String address);

  /// No description provided for @emailCopied.
  ///
  /// In en, this message translates to:
  /// **'No email app opened. The address is copied.'**
  String get emailCopied;

  /// No description provided for @moreAiTitle.
  ///
  /// In en, this message translates to:
  /// **'Want more?'**
  String get moreAiTitle;

  /// No description provided for @moreAiDetail.
  ///
  /// In en, this message translates to:
  /// **'We’re thinking of offering extra AI for a fee. It isn’t available yet, but if enough people want it, we’ll build it. Interested? Let us know.'**
  String get moreAiDetail;

  /// No description provided for @moreAiWrite.
  ///
  /// In en, this message translates to:
  /// **'Write to {address}'**
  String moreAiWrite(String address);

  /// No description provided for @setStartScreen.
  ///
  /// In en, this message translates to:
  /// **'Set start screen'**
  String get setStartScreen;

  /// No description provided for @openAppTo.
  ///
  /// In en, this message translates to:
  /// **'Open the app to {label} by default?'**
  String openAppTo(String label);

  /// No description provided for @setAction.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get setAction;

  /// No description provided for @downloadNotOriginal.
  ///
  /// In en, this message translates to:
  /// **'Your download of this class is not the original. To switch, remove it and download it again.'**
  String get downloadNotOriginal;

  /// No description provided for @downloadIsOriginal.
  ///
  /// In en, this message translates to:
  /// **'Your download of this class is the original. To switch, remove it and download it again.'**
  String get downloadIsOriginal;

  /// No description provided for @listenToIt.
  ///
  /// In en, this message translates to:
  /// **'Listen to it'**
  String get listenToIt;

  /// No description provided for @listenToOriginal.
  ///
  /// In en, this message translates to:
  /// **'Listen to the original'**
  String get listenToOriginal;

  /// No description provided for @downloadsInProgress.
  ///
  /// In en, this message translates to:
  /// **'Downloads ({count} in progress)'**
  String downloadsInProgress(int count);

  /// No description provided for @downloadClassesQuestion.
  ///
  /// In en, this message translates to:
  /// **'Download {count} classes?'**
  String downloadClassesQuestion(int count);

  /// No description provided for @downloadCapped.
  ///
  /// In en, this message translates to:
  /// **'{pending} classes here aren\'t downloaded yet. This downloads the first {batch}; download the rest afterwards.'**
  String downloadCapped(int pending, int batch);

  /// No description provided for @aboutAudio.
  ///
  /// In en, this message translates to:
  /// **'About {length} of audio.'**
  String aboutAudio(String length);

  /// No description provided for @downloadingClasses.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Downloading 1 class} other{Downloading {count} classes}}'**
  String downloadingClasses(int count);

  /// No description provided for @view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

  /// No description provided for @removeDownloadsQuestion.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Remove 1 download?} other{Remove {count} downloads?}}'**
  String removeDownloadsQuestion(int count);

  /// No description provided for @removeDownloadsDetail.
  ///
  /// In en, this message translates to:
  /// **'The files are deleted from this device. You can still stream the classes, or download them again.'**
  String get removeDownloadsDetail;

  /// No description provided for @playbackFailed.
  ///
  /// In en, this message translates to:
  /// **'Playback failed. Please try again.'**
  String get playbackFailed;

  /// No description provided for @summary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summary;

  /// No description provided for @notesChapters.
  ///
  /// In en, this message translates to:
  /// **'Chapters'**
  String get notesChapters;

  /// No description provided for @writeup.
  ///
  /// In en, this message translates to:
  /// **'Write-up'**
  String get writeup;

  /// No description provided for @notesLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language of the notes'**
  String get notesLanguage;

  /// No description provided for @playFromHere.
  ///
  /// In en, this message translates to:
  /// **'play from here'**
  String get playFromHere;

  /// No description provided for @chapterNumber.
  ///
  /// In en, this message translates to:
  /// **'Chapter {number}'**
  String chapterNumber(int number);

  /// No description provided for @chooseShiur.
  ///
  /// In en, this message translates to:
  /// **'Choose a shiur'**
  String get chooseShiur;

  /// No description provided for @shiurCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 shiur} other{{count} shiurim}}'**
  String shiurCount(int count);

  /// No description provided for @partsOnChapter.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 part} other{{count} parts}}'**
  String partsOnChapter(int count);

  /// No description provided for @partNumber.
  ///
  /// In en, this message translates to:
  /// **'Part {number}'**
  String partNumber(String number);

  /// No description provided for @notWholeText.
  ///
  /// In en, this message translates to:
  /// **'Not the whole text'**
  String get notWholeText;

  /// No description provided for @noFollowAlong.
  ///
  /// In en, this message translates to:
  /// **'Doesn\'t follow along in the text'**
  String get noFollowAlong;

  /// No description provided for @startShiur.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startShiur;

  /// No description provided for @continueShiur.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueShiur;

  /// No description provided for @continueShiurFrom.
  ///
  /// In en, this message translates to:
  /// **'Continue from {time}'**
  String continueShiurFrom(String time);

  /// No description provided for @anotherShiur.
  ///
  /// In en, this message translates to:
  /// **'another shiur'**
  String get anotherShiur;

  /// No description provided for @noneOnLine.
  ///
  /// In en, this message translates to:
  /// **'This shiur doesn\'t read this line'**
  String get noneOnLine;

  /// No description provided for @noneOnChapter.
  ///
  /// In en, this message translates to:
  /// **'Your shiur isn\'t on this chapter'**
  String get noneOnChapter;

  /// No description provided for @playingInstead.
  ///
  /// In en, this message translates to:
  /// **'{reason}; playing {playing}.'**
  String playingInstead(String reason, String playing);

  /// No description provided for @smallerText.
  ///
  /// In en, this message translates to:
  /// **'Smaller text'**
  String get smallerText;

  /// No description provided for @largerText.
  ///
  /// In en, this message translates to:
  /// **'Larger text'**
  String get largerText;

  /// No description provided for @themeAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get themeAuto;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themePaper.
  ///
  /// In en, this message translates to:
  /// **'Paper'**
  String get themePaper;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeAutoDetail.
  ///
  /// In en, this message translates to:
  /// **'Auto theme, follows the device'**
  String get themeAutoDetail;

  /// No description provided for @themeNamed.
  ///
  /// In en, this message translates to:
  /// **'{name} theme'**
  String themeNamed(String name);

  /// No description provided for @readingOptions.
  ///
  /// In en, this message translates to:
  /// **'Reading options'**
  String get readingOptions;

  /// No description provided for @startOfClass.
  ///
  /// In en, this message translates to:
  /// **'Start of class'**
  String get startOfClass;

  /// No description provided for @startOfChapterInClass.
  ///
  /// In en, this message translates to:
  /// **'Start of this chapter in the class'**
  String get startOfChapterInClass;

  /// No description provided for @startLabel.
  ///
  /// In en, this message translates to:
  /// **'{start} · {time} before {before}'**
  String startLabel(String start, String time, String before);

  /// No description provided for @thisLine.
  ///
  /// In en, this message translates to:
  /// **'this line'**
  String get thisLine;

  /// No description provided for @thisBlock.
  ///
  /// In en, this message translates to:
  /// **'this block'**
  String get thisBlock;

  /// No description provided for @playClassFromLine.
  ///
  /// In en, this message translates to:
  /// **'Play the class from this line'**
  String get playClassFromLine;

  /// No description provided for @playFromLine.
  ///
  /// In en, this message translates to:
  /// **'Play from this line'**
  String get playFromLine;

  /// No description provided for @playFromLineHint.
  ///
  /// In en, this message translates to:
  /// **'Play from this line ({hint})'**
  String playFromLineHint(String hint);

  /// No description provided for @follow.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get follow;

  /// No description provided for @followDetail.
  ///
  /// In en, this message translates to:
  /// **'Follow along: highlight and scroll to the line being discussed; tapping a line plays it'**
  String get followDetail;

  /// No description provided for @partsOfShiur.
  ///
  /// In en, this message translates to:
  /// **'Parts of this shiur'**
  String get partsOfShiur;

  /// No description provided for @continueReading.
  ///
  /// In en, this message translates to:
  /// **'Continue reading'**
  String get continueReading;

  /// No description provided for @nowListening.
  ///
  /// In en, this message translates to:
  /// **'Listening'**
  String get nowListening;

  /// No description provided for @nowPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get nowPaused;

  /// No description provided for @continueListening.
  ///
  /// In en, this message translates to:
  /// **'Continue listening'**
  String get continueListening;

  /// No description provided for @finishedClass.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get finishedClass;

  /// No description provided for @recentlyRead.
  ///
  /// In en, this message translates to:
  /// **'recently read'**
  String get recentlyRead;

  /// No description provided for @recentlyReadIn.
  ///
  /// In en, this message translates to:
  /// **'recently read in {part}'**
  String recentlyReadIn(String part);

  /// No description provided for @recentlyListened.
  ///
  /// In en, this message translates to:
  /// **'recently listened'**
  String get recentlyListened;

  /// No description provided for @recentlyListenedIn.
  ///
  /// In en, this message translates to:
  /// **'recently listened in {part}'**
  String recentlyListenedIn(String part);

  /// No description provided for @moreOf.
  ///
  /// In en, this message translates to:
  /// **'More: {what}'**
  String moreOf(String what);

  /// No description provided for @percentHeard.
  ///
  /// In en, this message translates to:
  /// **'{percent}% heard'**
  String percentHeard(int percent);

  /// No description provided for @hideSections.
  ///
  /// In en, this message translates to:
  /// **'Hide sections'**
  String get hideSections;

  /// No description provided for @showSections.
  ///
  /// In en, this message translates to:
  /// **'Show sections'**
  String get showSections;

  /// No description provided for @classUnavailable.
  ///
  /// In en, this message translates to:
  /// **'That class is not available right now.'**
  String get classUnavailable;

  /// No description provided for @allClassesOnChapter.
  ///
  /// In en, this message translates to:
  /// **'All {count} classes on this chapter'**
  String allClassesOnChapter(int count);

  /// No description provided for @noChapters.
  ///
  /// In en, this message translates to:
  /// **'This book has no chapters yet'**
  String get noChapters;

  /// No description provided for @classesBeside.
  ///
  /// In en, this message translates to:
  /// **'Classes on what comes before or after, that go on into this'**
  String get classesBeside;

  /// No description provided for @classLaterHere.
  ///
  /// In en, this message translates to:
  /// **'{chapter}, then here from {time}'**
  String classLaterHere(String chapter, String time);

  /// No description provided for @classUntilHere.
  ///
  /// In en, this message translates to:
  /// **'Here until {time}, then {chapter}'**
  String classUntilHere(String time, String chapter);

  /// No description provided for @fromStartOfClass.
  ///
  /// In en, this message translates to:
  /// **'From start of class ({time} earlier)'**
  String fromStartOfClass(String time);

  /// No description provided for @fromStartOfChapter.
  ///
  /// In en, this message translates to:
  /// **'From start of this chapter in the class ({time} earlier)'**
  String fromStartOfChapter(String time);

  /// No description provided for @playFrom.
  ///
  /// In en, this message translates to:
  /// **'Play from {time}'**
  String playFrom(String time);

  /// No description provided for @notInLibrary.
  ///
  /// In en, this message translates to:
  /// **'Not in the library'**
  String get notInLibrary;

  /// No description provided for @sectionHeadings.
  ///
  /// In en, this message translates to:
  /// **'Section headings'**
  String get sectionHeadings;

  /// No description provided for @studyGuide.
  ///
  /// In en, this message translates to:
  /// **'Study guide'**
  String get studyGuide;

  /// No description provided for @reading.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get reading;

  /// No description provided for @studyGuides.
  ///
  /// In en, this message translates to:
  /// **'Study guides'**
  String get studyGuides;

  /// No description provided for @studyGuidesDetail.
  ///
  /// In en, this message translates to:
  /// **'The class explained with the text, where available.'**
  String get studyGuidesDetail;

  /// No description provided for @studyGuidesWithTranslation.
  ///
  /// In en, this message translates to:
  /// **'The class translated and explained with the text, where available.'**
  String get studyGuidesWithTranslation;

  /// No description provided for @noGuideForClass.
  ///
  /// In en, this message translates to:
  /// **'No study guide for this class; showing the text'**
  String get noGuideForClass;

  /// No description provided for @studyGuideView.
  ///
  /// In en, this message translates to:
  /// **'Study guide view'**
  String get studyGuideView;

  /// No description provided for @translationInGuide.
  ///
  /// In en, this message translates to:
  /// **'Translation in the study guide'**
  String get translationInGuide;

  /// No description provided for @translationInGuideDetail.
  ///
  /// In en, this message translates to:
  /// **'The passages\' English, phrase by phrase.'**
  String get translationInGuideDetail;

  /// No description provided for @scrollTogetherDetail.
  ///
  /// In en, this message translates to:
  /// **'Scrolling one brings the other to the same passage.'**
  String get scrollTogetherDetail;

  /// No description provided for @guideTranslationBeside.
  ///
  /// In en, this message translates to:
  /// **'Translation and explanation of the class, beside the text.'**
  String get guideTranslationBeside;

  /// No description provided for @guideTranslationUnder.
  ///
  /// In en, this message translates to:
  /// **'Translation and explanation of the class, under the text.'**
  String get guideTranslationUnder;

  /// No description provided for @guideExplanationBeside.
  ///
  /// In en, this message translates to:
  /// **'Explanation of the class, beside the text.'**
  String get guideExplanationBeside;

  /// No description provided for @guideExplanationUnder.
  ///
  /// In en, this message translates to:
  /// **'Explanation of the class, under the text.'**
  String get guideExplanationUnder;

  /// No description provided for @needsConnection.
  ///
  /// In en, this message translates to:
  /// **'Needs a connection the first time.'**
  String get needsConnection;

  /// No description provided for @checkingGuide.
  ///
  /// In en, this message translates to:
  /// **'Checking for a study guide…'**
  String get checkingGuide;

  /// No description provided for @noGuideOnChapter.
  ///
  /// In en, this message translates to:
  /// **'None of the classes on this chapter has a study guide.'**
  String get noGuideOnChapter;

  /// No description provided for @classesNotice.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Class {numbers}: {notice}} other{Classes {numbers}: {notice}}}'**
  String classesNotice(int count, String numbers, String notice);

  /// No description provided for @guideOnlySome.
  ///
  /// In en, this message translates to:
  /// **'Only for classes that have a study guide. Turn it on and it shows when you play one.'**
  String get guideOnlySome;

  /// No description provided for @guideOnlySomeList.
  ///
  /// In en, this message translates to:
  /// **'Only for classes that have a study guide ({list}). Turn it on and it shows when you play one.'**
  String guideOnlySomeList(String list);

  /// No description provided for @seriesChapters.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{series}: chapter {ranges}} other{{series}: chapters {ranges}}}'**
  String seriesChapters(String series, int count, String ranges);

  /// No description provided for @continuesInChapter.
  ///
  /// In en, this message translates to:
  /// **'chapter {number}'**
  String continuesInChapter(int number);

  /// No description provided for @classOrdinalAt.
  ///
  /// In en, this message translates to:
  /// **'Class {ordinal} · {time}'**
  String classOrdinalAt(int ordinal, String time);

  /// No description provided for @classOrdinal.
  ///
  /// In en, this message translates to:
  /// **'Class {ordinal}'**
  String classOrdinal(int ordinal);

  /// No description provided for @section.
  ///
  /// In en, this message translates to:
  /// **'section'**
  String get section;

  /// No description provided for @playThis.
  ///
  /// In en, this message translates to:
  /// **'Play this {what} from {time}'**
  String playThis(String what, String time);

  /// No description provided for @playThisClass.
  ///
  /// In en, this message translates to:
  /// **'Play this {what}, class {ordinal}, from {time}'**
  String playThisClass(String what, int ordinal, String time);

  /// No description provided for @showInGuide.
  ///
  /// In en, this message translates to:
  /// **'Show in guide'**
  String get showInGuide;

  /// No description provided for @translation.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get translation;

  /// No description provided for @nowReading.
  ///
  /// In en, this message translates to:
  /// **'Now reading'**
  String get nowReading;

  /// No description provided for @showInTheText.
  ///
  /// In en, this message translates to:
  /// **'show in the text'**
  String get showInTheText;

  /// No description provided for @keepTogether.
  ///
  /// In en, this message translates to:
  /// **'Keep text and guide together'**
  String get keepTogether;

  /// No description provided for @textPercent.
  ///
  /// In en, this message translates to:
  /// **'Text {percent}%'**
  String textPercent(int percent);

  /// No description provided for @dividerLabel.
  ///
  /// In en, this message translates to:
  /// **'Text and study guide divider'**
  String get dividerLabel;

  /// No description provided for @aiDraft.
  ///
  /// In en, this message translates to:
  /// **'AI draft'**
  String get aiDraft;

  /// No description provided for @draft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get draft;

  /// No description provided for @editedAiDraft.
  ///
  /// In en, this message translates to:
  /// **'Edited AI draft'**
  String get editedAiDraft;

  /// No description provided for @edited.
  ///
  /// In en, this message translates to:
  /// **'Edited'**
  String get edited;

  /// No description provided for @reviewed.
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get reviewed;

  /// No description provided for @notReviewed.
  ///
  /// In en, this message translates to:
  /// **'not reviewed'**
  String get notReviewed;

  /// No description provided for @textChanged.
  ///
  /// In en, this message translates to:
  /// **'The chapter\'s text has changed since this guide was written.'**
  String get textChanged;

  /// No description provided for @chapterOverview.
  ///
  /// In en, this message translates to:
  /// **'Chapter overview'**
  String get chapterOverview;

  /// No description provided for @hearSumUp.
  ///
  /// In en, this message translates to:
  /// **'Hear him sum it up'**
  String get hearSumUp;

  /// No description provided for @playSection.
  ///
  /// In en, this message translates to:
  /// **'Play this section from {time}'**
  String playSection(String time);

  /// No description provided for @playSectionClass.
  ///
  /// In en, this message translates to:
  /// **'Play this section, class {ordinal}, from {time}'**
  String playSectionClass(String ordinal, String time);

  /// No description provided for @inShort.
  ///
  /// In en, this message translates to:
  /// **'In short:'**
  String get inShort;

  /// No description provided for @beingRead.
  ///
  /// In en, this message translates to:
  /// **'Being read'**
  String get beingRead;

  /// No description provided for @showInText.
  ///
  /// In en, this message translates to:
  /// **'Show in text'**
  String get showInText;

  /// No description provided for @noClassCovers.
  ///
  /// In en, this message translates to:
  /// **'No class recording covers this passage'**
  String get noClassCovers;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @openContentsOf.
  ///
  /// In en, this message translates to:
  /// **'{title}, open contents'**
  String openContentsOf(String title);

  /// No description provided for @foldSection.
  ///
  /// In en, this message translates to:
  /// **'Fold section'**
  String get foldSection;

  /// No description provided for @classContinuesIn.
  ///
  /// In en, this message translates to:
  /// **'The class continues in {chapter}'**
  String classContinuesIn(String chapter);

  /// No description provided for @kindExplanation.
  ///
  /// In en, this message translates to:
  /// **'Explanation'**
  String get kindExplanation;

  /// No description provided for @kindMashal.
  ///
  /// In en, this message translates to:
  /// **'Mashal'**
  String get kindMashal;

  /// No description provided for @kindKeypoint.
  ///
  /// In en, this message translates to:
  /// **'Key point'**
  String get kindKeypoint;

  /// No description provided for @kindQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get kindQuestion;

  /// No description provided for @kindStory.
  ///
  /// In en, this message translates to:
  /// **'Story'**
  String get kindStory;

  /// No description provided for @kindAvodah.
  ///
  /// In en, this message translates to:
  /// **'In practice'**
  String get kindAvodah;

  /// No description provided for @kindAside.
  ///
  /// In en, this message translates to:
  /// **'Aside'**
  String get kindAside;

  /// No description provided for @kindDigression.
  ///
  /// In en, this message translates to:
  /// **'Digression'**
  String get kindDigression;

  /// No description provided for @kindRecap.
  ///
  /// In en, this message translates to:
  /// **'Recap'**
  String get kindRecap;

  /// No description provided for @keypointLead.
  ///
  /// In en, this message translates to:
  /// **'Key point:'**
  String get keypointLead;

  /// No description provided for @avodahLead.
  ///
  /// In en, this message translates to:
  /// **'In practice:'**
  String get avodahLead;

  /// No description provided for @showDigression.
  ///
  /// In en, this message translates to:
  /// **'Show the digression'**
  String get showDigression;

  /// No description provided for @foldDigression.
  ///
  /// In en, this message translates to:
  /// **'Fold the digression'**
  String get foldDigression;

  /// No description provided for @wordCount.
  ///
  /// In en, this message translates to:
  /// **'{count} words'**
  String wordCount(int count);

  /// No description provided for @questionStudent.
  ///
  /// In en, this message translates to:
  /// **'Q (asked by a student): '**
  String get questionStudent;

  /// No description provided for @questionTeacher.
  ///
  /// In en, this message translates to:
  /// **'Q (the teacher\'s question): '**
  String get questionTeacher;

  /// No description provided for @questionPlain.
  ///
  /// In en, this message translates to:
  /// **'Q: '**
  String get questionPlain;

  /// No description provided for @caveatAll.
  ///
  /// In en, this message translates to:
  /// **'Classes in sub-sections, series and under More aren\'t included.'**
  String get caveatAll;

  /// No description provided for @caveatNested.
  ///
  /// In en, this message translates to:
  /// **'Classes in sub-sections and series aren\'t included.'**
  String get caveatNested;

  /// No description provided for @caveatMore.
  ///
  /// In en, this message translates to:
  /// **'Classes under More aren\'t included.'**
  String get caveatMore;

  /// No description provided for @downloadsNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start the downloads'**
  String get downloadsNotStarted;

  /// No description provided for @downloadNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t download this class'**
  String get downloadNotStarted;

  /// No description provided for @megabytes.
  ///
  /// In en, this message translates to:
  /// **'{size} MB'**
  String megabytes(String size);

  /// No description provided for @playClassFrom.
  ///
  /// In en, this message translates to:
  /// **'Play class {ordinal} from {time}'**
  String playClassFrom(String ordinal, String time);

  /// No description provided for @goals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get goals;

  /// No description provided for @noGoals.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have any goals yet'**
  String get noGoals;

  /// No description provided for @noGoalsDetail.
  ///
  /// In en, this message translates to:
  /// **'Would you like to set one? Find something you want to learn, and tap “Set as goal”.'**
  String get noGoalsDetail;

  /// No description provided for @browseClasses.
  ///
  /// In en, this message translates to:
  /// **'Browse classes'**
  String get browseClasses;

  /// No description provided for @browseText.
  ///
  /// In en, this message translates to:
  /// **'Browse the text'**
  String get browseText;

  /// No description provided for @setAsGoal.
  ///
  /// In en, this message translates to:
  /// **'Set as goal'**
  String get setAsGoal;

  /// No description provided for @yourGoal.
  ///
  /// In en, this message translates to:
  /// **'Your goal'**
  String get yourGoal;

  /// No description provided for @addToGoal.
  ///
  /// In en, this message translates to:
  /// **'Add to a goal'**
  String get addToGoal;

  /// No description provided for @setAGoal.
  ///
  /// In en, this message translates to:
  /// **'Set a goal'**
  String get setAGoal;

  /// No description provided for @goalName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get goalName;

  /// No description provided for @setGoal.
  ///
  /// In en, this message translates to:
  /// **'Set goal'**
  String get setGoal;

  /// No description provided for @orAddToGoal.
  ///
  /// In en, this message translates to:
  /// **'Or add to a goal you have'**
  String get orAddToGoal;

  /// No description provided for @classesDoneAlready.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You\'ve already heard 1 of these. It counts as done.} other{You\'ve already heard {count} of these. They count as done.}}'**
  String classesDoneAlready(int count);

  /// No description provided for @chaptersDoneAlready.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 of these is already done.} other{{count} of these are already done.}}'**
  String chaptersDoneAlready(int count);

  /// No description provided for @bigGoal.
  ///
  /// In en, this message translates to:
  /// **'That\'s a big one. You could also start with a part of it.'**
  String get bigGoal;

  /// No description provided for @nothingForGoal.
  ///
  /// In en, this message translates to:
  /// **'There is nothing here to set as a goal.'**
  String get nothingForGoal;

  /// No description provided for @goalSet.
  ///
  /// In en, this message translates to:
  /// **'Goal set'**
  String get goalSet;

  /// No description provided for @addedToGoal.
  ///
  /// In en, this message translates to:
  /// **'Added to {name}'**
  String addedToGoal(String name);

  /// No description provided for @alreadyInGoal.
  ///
  /// In en, this message translates to:
  /// **'Already in {name}'**
  String alreadyInGoal(String name);

  /// No description provided for @resumeGoal.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get resumeGoal;

  /// No description provided for @startGoal.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startGoal;

  /// No description provided for @listen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listen;

  /// No description provided for @nextInGoal.
  ///
  /// In en, this message translates to:
  /// **'Next: {title}'**
  String nextInGoal(String title);

  /// No description provided for @timeLeft.
  ///
  /// In en, this message translates to:
  /// **'{time} left'**
  String timeLeft(String time);

  /// No description provided for @classesDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total, plural, =1{1 class} other{{total} classes}}'**
  String classesDone(int done, int total);

  /// No description provided for @chaptersDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total, plural, =1{1 chapter} other{{total} chapters}}'**
  String chaptersDone(int done, int total);

  /// No description provided for @heardLately.
  ///
  /// In en, this message translates to:
  /// **'{time} heard in the last 7 days'**
  String heardLately(String time);

  /// No description provided for @chaptersLately.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 chapter} other{{count} chapters}} in the last 7 days'**
  String chaptersLately(int count);

  /// No description provided for @classesLeft.
  ///
  /// In en, this message translates to:
  /// **'About {time} of classes left'**
  String classesLeft(String time);

  /// No description provided for @classesLeftOn.
  ///
  /// In en, this message translates to:
  /// **'About {time} of classes left, on {count} of {total} chapters'**
  String classesLeftOn(String time, int count, int total);

  /// No description provided for @goalFinished.
  ///
  /// In en, this message translates to:
  /// **'You finished {name}!'**
  String goalFinished(String name);

  /// No description provided for @finishedOn.
  ///
  /// In en, this message translates to:
  /// **'Finished {date}'**
  String finishedOn(String date);

  /// No description provided for @finishedGoals.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get finishedGoals;

  /// No description provided for @renameGoal.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get renameGoal;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @deleteGoal.
  ///
  /// In en, this message translates to:
  /// **'Delete goal'**
  String get deleteGoal;

  /// No description provided for @deleteGoalQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete this goal?'**
  String get deleteGoalQuestion;

  /// No description provided for @deleteGoalDetail.
  ///
  /// In en, this message translates to:
  /// **'What you marked or heard stays marked.'**
  String get deleteGoalDetail;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @goalGone.
  ///
  /// In en, this message translates to:
  /// **'This goal was deleted'**
  String get goalGone;

  /// No description provided for @removeFromGoal.
  ///
  /// In en, this message translates to:
  /// **'Remove from goal'**
  String get removeFromGoal;

  /// No description provided for @doneUpToHere.
  ///
  /// In en, this message translates to:
  /// **'Done up to here'**
  String get doneUpToHere;

  /// No description provided for @markDone.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get markDone;

  /// No description provided for @doneWord.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneWord;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @markChapterDone.
  ///
  /// In en, this message translates to:
  /// **'Mark chapter done'**
  String get markChapterDone;

  /// No description provided for @doneInGoal.
  ///
  /// In en, this message translates to:
  /// **'{progress} in {name}'**
  String doneInGoal(String progress, String name);

  /// No description provided for @seeGoal.
  ///
  /// In en, this message translates to:
  /// **'See goal'**
  String get seeGoal;

  /// No description provided for @heardOnChapter.
  ///
  /// In en, this message translates to:
  /// **'You\'ve heard the class on this chapter. Is it done?'**
  String get heardOnChapter;

  /// No description provided for @noPreference.
  ///
  /// In en, this message translates to:
  /// **'No preference'**
  String get noPreference;

  /// No description provided for @onChapters.
  ///
  /// In en, this message translates to:
  /// **'On {count} of {total} chapters'**
  String onChapters(int count, int total);

  /// No description provided for @notAvailableAnyMore.
  ///
  /// In en, this message translates to:
  /// **'No longer in the library'**
  String get notAvailableAnyMore;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectedCount(int count);

  /// No description provided for @addToFavorites.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get addToFavorites;

  /// No description provided for @moreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get moreActions;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @accountSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get accountSignIn;

  /// No description provided for @accountSignInDetail.
  ///
  /// In en, this message translates to:
  /// **'Optional. Your goals on all your devices'**
  String get accountSignInDetail;

  /// No description provided for @accountSignInAgain.
  ///
  /// In en, this message translates to:
  /// **'Sign in again'**
  String get accountSignInAgain;

  /// No description provided for @accountGoalsLine.
  ///
  /// In en, this message translates to:
  /// **'These goals are saved on this device only.'**
  String get accountGoalsLine;

  /// No description provided for @accountGoalsLineDismiss.
  ///
  /// In en, this message translates to:
  /// **'Don\'t show this again'**
  String get accountGoalsLineDismiss;

  /// No description provided for @accountHaveGoals.
  ///
  /// In en, this message translates to:
  /// **'Have goals on another device? Sign in'**
  String get accountHaveGoals;

  /// No description provided for @accountIntro.
  ///
  /// In en, this message translates to:
  /// **'{app} uses a Torah Learning Tools account. We\'ll email you a code. No password needed.'**
  String accountIntro(String app);

  /// No description provided for @accountOptional.
  ///
  /// In en, this message translates to:
  /// **'Everything in the app also works without signing in.'**
  String get accountOptional;

  /// No description provided for @accountEmail.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get accountEmail;

  /// No description provided for @accountEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the email address. It should look like name@example.com.'**
  String get accountEmailInvalid;

  /// No description provided for @accountDidYouMean.
  ///
  /// In en, this message translates to:
  /// **'Did you mean {email}?'**
  String accountDidYouMean(String email);

  /// No description provided for @accountSendCode.
  ///
  /// In en, this message translates to:
  /// **'Email me a code'**
  String get accountSendCode;

  /// No description provided for @accountSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get accountSending;

  /// No description provided for @accountOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Connect to the internet and try again.'**
  String get accountOffline;

  /// No description provided for @accountWaitMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Too many tries. Wait 1 minute.} other{Too many tries. Wait {count} minutes.}}'**
  String accountWaitMinutes(int count);

  /// No description provided for @accountSendFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t send the email. Try again in a few minutes.'**
  String get accountSendFailed;

  /// No description provided for @accountError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get accountError;

  /// No description provided for @accountCheckEmail.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get accountCheckEmail;

  /// No description provided for @accountCodeSentTo.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to:'**
  String get accountCodeSentTo;

  /// No description provided for @accountChangeEmail.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get accountChangeEmail;

  /// No description provided for @accountCode.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get accountCode;

  /// No description provided for @accountCodeHelp.
  ///
  /// In en, this message translates to:
  /// **'You can read the email on any device, and type the code here. If it isn\'t there, look in spam.'**
  String get accountCodeHelp;

  /// No description provided for @accountCodeHelpLink.
  ///
  /// In en, this message translates to:
  /// **'Tap the button in the email on this device, or type the code here. If the email isn\'t there, look in spam.'**
  String get accountCodeHelpLink;

  /// No description provided for @accountLinkQuestion.
  ///
  /// In en, this message translates to:
  /// **'Sign in on this device?'**
  String get accountLinkQuestion;

  /// No description provided for @accountLinkSwitch.
  ///
  /// In en, this message translates to:
  /// **'You\'re signed in as another address. This will sign that account out:'**
  String get accountLinkSwitch;

  /// No description provided for @accountLinkDead.
  ///
  /// In en, this message translates to:
  /// **'This link has expired or was already used. Use the newest email, or get a new code.'**
  String get accountLinkDead;

  /// No description provided for @accountSigningIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in…'**
  String get accountSigningIn;

  /// No description provided for @accountContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get accountContinue;

  /// No description provided for @accountChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get accountChecking;

  /// No description provided for @accountCodeWrong.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{That code isn\'t right. 1 try left.} other{That code isn\'t right. {count} tries left.}}'**
  String accountCodeWrong(int count);

  /// No description provided for @accountCodeLocked.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong codes. Get a new one to go on.'**
  String get accountCodeLocked;

  /// No description provided for @accountCodeExpired.
  ///
  /// In en, this message translates to:
  /// **'This code has expired. Get a new one to go on.'**
  String get accountCodeExpired;

  /// No description provided for @accountSendAgain.
  ///
  /// In en, this message translates to:
  /// **'Send it again'**
  String get accountSendAgain;

  /// No description provided for @accountSendAgainIn.
  ///
  /// In en, this message translates to:
  /// **'Send it again (in {seconds} s)'**
  String accountSendAgainIn(int seconds);

  /// No description provided for @accountSendNewCode.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get accountSendNewCode;

  /// No description provided for @accountSentAgain.
  ///
  /// In en, this message translates to:
  /// **'Sent again. The code in either email works.'**
  String get accountSentAgain;

  /// No description provided for @accountSignedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email}'**
  String accountSignedInAs(String email);

  /// No description provided for @accountAddQuestion.
  ///
  /// In en, this message translates to:
  /// **'Add what\'s on this device to your account?'**
  String get accountAddQuestion;

  /// No description provided for @accountAddDetail.
  ///
  /// In en, this message translates to:
  /// **'If this is someone else\'s, choose “Not now”. Once added, it can\'t be separated again.\n\nIf you choose “Not now”, it stays on this device but is hidden until you sign out. You can add it later from the Account page.'**
  String get accountAddDetail;

  /// No description provided for @accountAddCounts.
  ///
  /// In en, this message translates to:
  /// **'On this device: {items}'**
  String accountAddCounts(String items);

  /// No description provided for @accountCountGoals.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 goal} other{{count} goals}}'**
  String accountCountGoals(int count);

  /// No description provided for @accountCountDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 marked done} other{{count} marked done}}'**
  String accountCountDone(int count);

  /// No description provided for @accountCountFavorites.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 favorite} other{{count} favorites}}'**
  String accountCountFavorites(int count);

  /// No description provided for @accountCountListening.
  ///
  /// In en, this message translates to:
  /// **'listening history'**
  String get accountCountListening;

  /// No description provided for @accountAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to my account'**
  String get accountAdd;

  /// No description provided for @accountNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get accountNotNow;

  /// No description provided for @accountAddDeviceData.
  ///
  /// In en, this message translates to:
  /// **'Add what\'s saved on this device'**
  String get accountAddDeviceData;

  /// No description provided for @accountSameEverywhere.
  ///
  /// In en, this message translates to:
  /// **'A Torah Learning Tools account. It also works in Chassidus Archive, Emunas and Shaar HaYichud. Each app keeps its own goals.'**
  String get accountSameEverywhere;

  /// No description provided for @accountSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced: {when}'**
  String accountSynced(String when);

  /// No description provided for @accountSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get accountSyncing;

  /// No description provided for @accountSyncOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Changes are kept here and sync later.'**
  String get accountSyncOffline;

  /// No description provided for @accountSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sync. Changes are kept here, and the app will try again.'**
  String get accountSyncFailed;

  /// No description provided for @accountSyncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get accountSyncNow;

  /// No description provided for @accountSessionEnded.
  ///
  /// In en, this message translates to:
  /// **'This device was signed out. What you have here still works, but doesn\'t sync.'**
  String get accountSessionEnded;

  /// No description provided for @accountWhatSyncs.
  ///
  /// In en, this message translates to:
  /// **'Synced: goals, what you marked done, favorites, recently played, your place in each class, and listening choices.'**
  String get accountWhatSyncs;

  /// No description provided for @accountWhatDoesnt.
  ///
  /// In en, this message translates to:
  /// **'On this device only: downloads, start screen, app language and appearance.'**
  String get accountWhatDoesnt;

  /// No description provided for @accountPasskeys.
  ///
  /// In en, this message translates to:
  /// **'Passkeys'**
  String get accountPasskeys;

  /// No description provided for @accountPasskeyAddedOn.
  ///
  /// In en, this message translates to:
  /// **'Added {date}'**
  String accountPasskeyAddedOn(String date);

  /// No description provided for @accountPasskeyRemoveQuestion.
  ///
  /// In en, this message translates to:
  /// **'Remove this passkey?'**
  String get accountPasskeyRemoveQuestion;

  /// No description provided for @accountPasskeyRemoveDetail.
  ///
  /// In en, this message translates to:
  /// **'It won\'t sign you in any more. Your device may still list it until you delete it in the device\'s password settings. You can still sign in with your email.'**
  String get accountPasskeyRemoveDetail;

  /// No description provided for @accountDevices.
  ///
  /// In en, this message translates to:
  /// **'Signed-in devices'**
  String get accountDevices;

  /// No description provided for @accountThisDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get accountThisDevice;

  /// No description provided for @accountLastUsed.
  ///
  /// In en, this message translates to:
  /// **'Last used: {when}'**
  String accountLastUsed(String when);

  /// No description provided for @accountDeviceSignOutQuestion.
  ///
  /// In en, this message translates to:
  /// **'Sign out {device}?'**
  String accountDeviceSignOutQuestion(String device);

  /// No description provided for @accountDeviceSignOutDetail.
  ///
  /// In en, this message translates to:
  /// **'It will stop syncing. What is already on it stays there until someone signs out on it.'**
  String get accountDeviceSignOutDetail;

  /// No description provided for @accountSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get accountSignOut;

  /// No description provided for @accountSigningOut.
  ///
  /// In en, this message translates to:
  /// **'Signing out…'**
  String get accountSigningOut;

  /// No description provided for @accountDeviceSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get accountDeviceSignOut;

  /// No description provided for @accountOnWeb.
  ///
  /// In en, this message translates to:
  /// **'Web'**
  String get accountOnWeb;

  /// No description provided for @accountOnAndroid.
  ///
  /// In en, this message translates to:
  /// **'Android'**
  String get accountOnAndroid;

  /// No description provided for @accountOnApple.
  ///
  /// In en, this message translates to:
  /// **'iPhone or iPad'**
  String get accountOnApple;

  /// No description provided for @accountSignOutQuestion.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get accountSignOutQuestion;

  /// No description provided for @accountSignOutDetail.
  ///
  /// In en, this message translates to:
  /// **'Your goals and other saved data will be removed from this device. They stay in your account, and come back when you sign in. Downloads stay here.'**
  String get accountSignOutDetail;

  /// No description provided for @accountSignOutUnsynced.
  ///
  /// In en, this message translates to:
  /// **'Some changes may not have synced yet. They\'ll be kept hidden on this device, and sync when you sign in here again. Downloads stay here.'**
  String get accountSignOutUnsynced;

  /// No description provided for @accountDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accountDelete;

  /// No description provided for @accountDeleteDetail.
  ///
  /// In en, this message translates to:
  /// **'This deletes your Torah Learning Tools account and everything saved in it, from Chassidus Archive, Emunas and Shaar HaYichud. It can\'t be undone. Devices that are signed in stop syncing; what is already on them stays until it is removed there.'**
  String get accountDeleteDetail;

  /// No description provided for @accountDeleteKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep this app\'s goals and other saved data on this device'**
  String get accountDeleteKeep;

  /// No description provided for @accountDeleteSendCode.
  ///
  /// In en, this message translates to:
  /// **'Email me a code to delete it'**
  String get accountDeleteSendCode;

  /// No description provided for @accountDeleteFinal.
  ///
  /// In en, this message translates to:
  /// **'Delete your account for good?'**
  String get accountDeleteFinal;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account was deleted'**
  String get accountDeleted;

  /// No description provided for @accountPasskeysDetail.
  ///
  /// In en, this message translates to:
  /// **'They sign you in without a code: in our apps, and on accounts.torahlearningtools.com.'**
  String get accountPasskeysDetail;

  /// No description provided for @accountUsePasskey.
  ///
  /// In en, this message translates to:
  /// **'Use fingerprint, face or screen lock'**
  String get accountUsePasskey;

  /// No description provided for @accountPasskeyAdd.
  ///
  /// In en, this message translates to:
  /// **'Sign in without a code'**
  String get accountPasskeyAdd;

  /// No description provided for @accountPasskeyExplain.
  ///
  /// In en, this message translates to:
  /// **'Next time, unlock your device to sign in, with no email. This is called a passkey. Your fingerprint and face stay on the device; we never get them.'**
  String get accountPasskeyExplain;

  /// No description provided for @accountPasskeyShared.
  ///
  /// In en, this message translates to:
  /// **'Anyone who can unlock this device will be able to sign in to your account. Add one only on a device that is yours.'**
  String get accountPasskeyShared;

  /// No description provided for @accountPasskeyAdded.
  ///
  /// In en, this message translates to:
  /// **'Passkey added'**
  String get accountPasskeyAdded;

  /// No description provided for @accountPasskeyNone.
  ///
  /// In en, this message translates to:
  /// **'No passkey for your account was found here. Sign in with your email instead.'**
  String get accountPasskeyNone;

  /// No description provided for @accountPasskeyExists.
  ///
  /// In en, this message translates to:
  /// **'This device already has a passkey for your account.'**
  String get accountPasskeyExists;

  /// No description provided for @accountPasskeyFailed.
  ///
  /// In en, this message translates to:
  /// **'The passkey didn\'t work. You can still sign in with your email.'**
  String get accountPasskeyFailed;

  /// No description provided for @sleepTimer.
  ///
  /// In en, this message translates to:
  /// **'Sleep timer'**
  String get sleepTimer;

  /// No description provided for @sleepTimerDetail.
  ///
  /// In en, this message translates to:
  /// **'Playback pauses by itself'**
  String get sleepTimerDetail;

  /// No description provided for @sleepAtClassEnd.
  ///
  /// In en, this message translates to:
  /// **'End of this class'**
  String get sleepAtClassEnd;

  /// No description provided for @sleepAfterMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String sleepAfterMinutes(int count);

  /// No description provided for @sleepAddMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Add 1 minute} other{Add {count} minutes}}'**
  String sleepAddMinutes(int count);

  /// No description provided for @sleepTimerOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off timer'**
  String get sleepTimerOff;

  /// No description provided for @sleepTimerLeft.
  ///
  /// In en, this message translates to:
  /// **'Sleep timer: {count} min left'**
  String sleepTimerLeft(int count);

  /// No description provided for @sleepTimerAtClassEnd.
  ///
  /// In en, this message translates to:
  /// **'Sleep timer: end of this class'**
  String get sleepTimerAtClassEnd;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @searchBox.
  ///
  /// In en, this message translates to:
  /// **'Search or ask a question'**
  String get searchBox;

  /// No description provided for @searchIntro.
  ///
  /// In en, this message translates to:
  /// **'Search inside the classes'**
  String get searchIntro;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Type a teacher, a sefer, a title, or a question in your own words, in English, Hebrew or Yiddish. Tap a result to hear that part of the class.'**
  String get searchHint;

  /// No description provided for @searchTry.
  ///
  /// In en, this message translates to:
  /// **'Try asking'**
  String get searchTry;

  /// No description provided for @searchExampleJoy.
  ///
  /// In en, this message translates to:
  /// **'How can I be happy when things are hard?'**
  String get searchExampleJoy;

  /// No description provided for @searchExampleWorld.
  ///
  /// In en, this message translates to:
  /// **'Why did Hashem create the world?'**
  String get searchExampleWorld;

  /// No description provided for @searchExampleDavening.
  ///
  /// In en, this message translates to:
  /// **'What should I think about before davening?'**
  String get searchExampleDavening;

  /// No description provided for @searchAnswerIntro.
  ///
  /// In en, this message translates to:
  /// **'AI can also write you an answer from the classes. Ask a question, then tap “Answer with AI”.'**
  String get searchAnswerIntro;

  /// No description provided for @searchAnswerIntroSignIn.
  ///
  /// In en, this message translates to:
  /// **'Once you’re signed in, AI can also write you an answer from the classes.'**
  String get searchAnswerIntroSignIn;

  /// No description provided for @searchCovered.
  ///
  /// In en, this message translates to:
  /// **'Searches inside {count} of {all} classes so far ({percent}%), and finds the rest by title.'**
  String searchCovered(int count, int all, int percent);

  /// No description provided for @searchCoverGrows.
  ///
  /// In en, this message translates to:
  /// **'Each class has to be prepared before it can be searched inside. We add more every week, and it will take a few months until all of them are in.'**
  String get searchCoverGrows;

  /// No description provided for @searchByTitle.
  ///
  /// In en, this message translates to:
  /// **'By title'**
  String get searchByTitle;

  /// What was looked for in place of what was typed: this week's parsha by its name
  ///
  /// In en, this message translates to:
  /// **'Searched for: {text}'**
  String searchedFor(String text);

  /// No description provided for @searchInside.
  ///
  /// In en, this message translates to:
  /// **'Inside the classes'**
  String get searchInside;

  /// No description provided for @searchByAi.
  ///
  /// In en, this message translates to:
  /// **'Nearest in meaning first. Found by AI, from notes written by AI: expect mistakes. The class itself is the source.'**
  String get searchByAi;

  /// No description provided for @searchNoConnection.
  ///
  /// In en, this message translates to:
  /// **'Searching inside the classes needs an internet connection.'**
  String get searchNoConnection;

  /// No description provided for @searchNothingInside.
  ///
  /// In en, this message translates to:
  /// **'Nothing close to this inside the classes.'**
  String get searchNothingInside;

  /// No description provided for @searchAllClasses.
  ///
  /// In en, this message translates to:
  /// **'All {count} classes'**
  String searchAllClasses(int count);

  /// No description provided for @searchAllMoments.
  ///
  /// In en, this message translates to:
  /// **'All {count} places'**
  String searchAllMoments(int count);

  /// No description provided for @answerAsk.
  ///
  /// In en, this message translates to:
  /// **'Answer with AI'**
  String get answerAsk;

  /// No description provided for @answerSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in for an answer with AI'**
  String get answerSignIn;

  /// No description provided for @answerBusy.
  ///
  /// In en, this message translates to:
  /// **'Reading the classes…'**
  String get answerBusy;

  /// No description provided for @answerNote.
  ///
  /// In en, this message translates to:
  /// **'Written by AI from the AI notes on these classes. Expect mistakes: tap a number to hear the class itself. For a question of practice, ask a rav.'**
  String get answerNote;

  /// No description provided for @answerSent.
  ///
  /// In en, this message translates to:
  /// **'Your question is sent to Claude, Anthropic’s AI, with nothing that says who you are.'**
  String get answerSent;

  /// No description provided for @answerOff.
  ///
  /// In en, this message translates to:
  /// **'Notice anything off, or something that shouldn’t be here? Report it and we’ll look into it, or write to {address}.'**
  String answerOff(String address);

  /// No description provided for @answerReport.
  ///
  /// In en, this message translates to:
  /// **'Report this answer'**
  String get answerReport;

  /// No description provided for @answerReported.
  ///
  /// In en, this message translates to:
  /// **'Reported. Thank you. This answer won’t be given to anyone else. Your own copy stays until you delete it or its 30 days are up.'**
  String get answerReported;

  /// No description provided for @answerAgain.
  ///
  /// In en, this message translates to:
  /// **'Ask again'**
  String get answerAgain;

  /// No description provided for @answerSaved.
  ///
  /// In en, this message translates to:
  /// **'The question and its answer are saved for you for 30 days. You can delete them at any time.'**
  String get answerSaved;

  /// No description provided for @answerFrom.
  ///
  /// In en, this message translates to:
  /// **'Your saved answer from {date}. Kept until {until}.'**
  String answerFrom(String date, String until);

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your recent questions'**
  String get historyTitle;

  /// No description provided for @historyKept.
  ///
  /// In en, this message translates to:
  /// **'Each answer is kept for 30 days from when you asked.'**
  String get historyKept;

  /// No description provided for @historyAll.
  ///
  /// In en, this message translates to:
  /// **'All {count} questions'**
  String historyAll(int count);

  /// No description provided for @historyDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete the question: {question}'**
  String historyDelete(String question);

  /// No description provided for @historyDeleteQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete this question and its answer?'**
  String get historyDeleteQuestion;

  /// No description provided for @historyDeleteAllQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete all your questions and their answers?'**
  String get historyDeleteAllQuestion;

  /// No description provided for @historyDeleteDetail.
  ///
  /// In en, this message translates to:
  /// **'They will be gone from the site and from the app.'**
  String get historyDeleteDetail;

  /// No description provided for @historyDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted.'**
  String get historyDeleted;

  /// No description provided for @historyDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Not deleted. Try again in a moment.'**
  String get historyDeleteFailed;

  /// No description provided for @answerFromPublic.
  ///
  /// In en, this message translates to:
  /// **'Your saved answer from {date}. Kept while it’s public.'**
  String answerFromPublic(String date);

  /// No description provided for @answerPublicTag.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get answerPublicTag;

  /// No description provided for @answerReportedLink.
  ///
  /// In en, this message translates to:
  /// **'Its public link no longer works.'**
  String get answerReportedLink;

  /// No description provided for @historyPublicKept.
  ///
  /// In en, this message translates to:
  /// **'Public ones stay until you take them down.'**
  String get historyPublicKept;

  /// No description provided for @historyDeleteLinks.
  ///
  /// In en, this message translates to:
  /// **'Public links to them will stop working too.'**
  String get historyDeleteLinks;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied, with its link.'**
  String get linkCopied;

  /// No description provided for @openOnWebsite.
  ///
  /// In en, this message translates to:
  /// **'Open on the website'**
  String get openOnWebsite;

  /// No description provided for @classNotHere.
  ///
  /// In en, this message translates to:
  /// **'This class isn’t in the app. It may have been added to the website since the app was last updated.'**
  String get classNotHere;

  /// No description provided for @shareAnswer.
  ///
  /// In en, this message translates to:
  /// **'Share this answer'**
  String get shareAnswer;

  /// No description provided for @historyShare.
  ///
  /// In en, this message translates to:
  /// **'Share the answer to: {question}'**
  String historyShare(String question);

  /// No description provided for @sharePublic.
  ///
  /// In en, this message translates to:
  /// **'Public: anyone with the link can see it.'**
  String get sharePublic;

  /// No description provided for @shareQuestion.
  ///
  /// In en, this message translates to:
  /// **'Make this answer public?'**
  String get shareQuestion;

  /// No description provided for @shareDetail.
  ///
  /// In en, this message translates to:
  /// **'Anyone with the link will see your question, the answer and its classes, without your name. It stays up until you take it down.'**
  String get shareDetail;

  /// No description provided for @sharePrivate.
  ///
  /// In en, this message translates to:
  /// **'If the question says something private, don’t share it.'**
  String get sharePrivate;

  /// No description provided for @shareCreate.
  ///
  /// In en, this message translates to:
  /// **'Create link'**
  String get shareCreate;

  /// No description provided for @shareFailed.
  ///
  /// In en, this message translates to:
  /// **'The link wasn’t made. Try again in a moment.'**
  String get shareFailed;

  /// No description provided for @shareReady.
  ///
  /// In en, this message translates to:
  /// **'Your link is ready'**
  String get shareReady;

  /// No description provided for @shareCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get shareCopy;

  /// No description provided for @shareCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied.'**
  String get shareCopied;

  /// No description provided for @shareTakeDown.
  ///
  /// In en, this message translates to:
  /// **'Take down'**
  String get shareTakeDown;

  /// No description provided for @shareTakeDownQuestion.
  ///
  /// In en, this message translates to:
  /// **'Take down this answer?'**
  String get shareTakeDownQuestion;

  /// No description provided for @shareTakeDownDetail.
  ///
  /// In en, this message translates to:
  /// **'The link will stop working for everyone you sent it to. Your own copy stays for 30 days from when you asked.'**
  String get shareTakeDownDetail;

  /// No description provided for @shareTakeDownFailed.
  ///
  /// In en, this message translates to:
  /// **'Not taken down. Try again in a moment.'**
  String get shareTakeDownFailed;

  /// No description provided for @answerReportFailed.
  ///
  /// In en, this message translates to:
  /// **'The report didn’t go through. Try again in a moment.'**
  String get answerReportFailed;

  /// No description provided for @answerNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing in the classes is close enough to answer this from.'**
  String get answerNone;

  /// No description provided for @answerShort.
  ///
  /// In en, this message translates to:
  /// **'Ask in a few words more.'**
  String get answerShort;

  /// No description provided for @answerFailed.
  ///
  /// In en, this message translates to:
  /// **'No answer came. Try again in a moment.'**
  String get answerFailed;

  /// No description provided for @answerDayUsedUp.
  ///
  /// In en, this message translates to:
  /// **'Today’s AI answers are used up. Each one costs us money, so there is a small daily budget for everyone together.'**
  String get answerDayUsedUp;

  /// No description provided for @answerMonthUsedUp.
  ///
  /// In en, this message translates to:
  /// **'This month’s AI answers are used up. Each one costs us money, so there is a small monthly budget for everyone together.'**
  String get answerMonthUsedUp;

  /// No description provided for @answerYourDayUsedUp.
  ///
  /// In en, this message translates to:
  /// **'You have used all your AI answers for today.'**
  String get answerYourDayUsedUp;

  /// No description provided for @answerYourMonthUsedUp.
  ///
  /// In en, this message translates to:
  /// **'You have used all your AI answers for this month.'**
  String get answerYourMonthUsedUp;

  /// No description provided for @answerBack.
  ///
  /// In en, this message translates to:
  /// **'There will be more from {when}. Until then, search works as always.'**
  String answerBack(String when);

  /// No description provided for @answerOwnAi.
  ///
  /// In en, this message translates to:
  /// **'You can also ask in your own AI, such as Claude or ChatGPT, and it will look inside these classes for you.'**
  String get answerOwnAi;

  /// No description provided for @answerOwnAiHow.
  ///
  /// In en, this message translates to:
  /// **'How to connect it: {address}'**
  String answerOwnAiHow(String address);

  /// No description provided for @answerLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 left today} other{{count} left today}}'**
  String answerLeft(int count);

  /// No description provided for @answerSource.
  ///
  /// In en, this message translates to:
  /// **'Source {number}, play from {time}'**
  String answerSource(int number, String time);

  /// No description provided for @dataOnce.
  ///
  /// In en, this message translates to:
  /// **'A one-time internet connection is needed to download the texts and the catalog. After that, internet is only needed for classes you haven\'t downloaded.'**
  String get dataOnce;

  /// No description provided for @dataDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading the texts and the catalog…'**
  String get dataDownloading;

  /// No description provided for @dataOffline.
  ///
  /// In en, this message translates to:
  /// **'There is no internet connection. The download will start by itself when there is.'**
  String get dataOffline;

  /// No description provided for @dataServer.
  ///
  /// In en, this message translates to:
  /// **'The download isn\'t working right now. It will be tried again by itself.'**
  String get dataServer;

  /// No description provided for @dataNoRoom.
  ///
  /// In en, this message translates to:
  /// **'There isn\'t enough room on this device. The download will go on when there is.'**
  String get dataNoRoom;

  /// No description provided for @dataOldApp.
  ///
  /// In en, this message translates to:
  /// **'This version of the app is too old to get its texts. Please update the app.'**
  String get dataOldApp;

  /// No description provided for @dataTryNow.
  ///
  /// In en, this message translates to:
  /// **'Try now'**
  String get dataTryNow;

  /// No description provided for @dataKept.
  ///
  /// In en, this message translates to:
  /// **'What you saved is still here.'**
  String get dataKept;

  /// No description provided for @dataRest.
  ///
  /// In en, this message translates to:
  /// **'Downloading the rest of the texts and notes: {percent}'**
  String dataRest(String percent);

  /// No description provided for @dataRestOffline.
  ///
  /// In en, this message translates to:
  /// **'The rest of the texts and notes will download when there is internet.'**
  String get dataRestOffline;

  /// No description provided for @dataRestStopped.
  ///
  /// In en, this message translates to:
  /// **'The rest of the texts and notes will download later.'**
  String get dataRestStopped;

  /// No description provided for @playlistMake.
  ///
  /// In en, this message translates to:
  /// **'Make a playlist'**
  String get playlistMake;

  /// No description provided for @playlistMakeHow.
  ///
  /// In en, this message translates to:
  /// **'AI picks parts of classes on this for you to hear, one after another. What you typed is sent to Claude, Anthropic’s AI, with nothing that says who you are.'**
  String get playlistMakeHow;

  /// No description provided for @playlistSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to make a playlist'**
  String get playlistSignIn;

  /// No description provided for @playlistIn.
  ///
  /// In en, this message translates to:
  /// **'Playlist in {languages}'**
  String playlistIn(String languages);

  /// No description provided for @twoLanguages.
  ///
  /// In en, this message translates to:
  /// **'{first} and {second}'**
  String twoLanguages(String first, String second);

  /// No description provided for @playlistOpen.
  ///
  /// In en, this message translates to:
  /// **'Your playlists on this'**
  String get playlistOpen;

  /// No description provided for @playlistNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing was found on this in {languages} so far. More classes can be searched inside every week, so there may be something later.'**
  String playlistNone(String languages);

  /// No description provided for @playlistUsedUp.
  ///
  /// In en, this message translates to:
  /// **'You have had everything found on this in {languages} so far'**
  String playlistUsedUp(String languages);

  /// No description provided for @playlistUsedUpWhy.
  ///
  /// In en, this message translates to:
  /// **'More classes can be searched inside every week, so there may be more later.'**
  String get playlistUsedUpWhy;

  /// No description provided for @playlistAddLanguage.
  ///
  /// In en, this message translates to:
  /// **'Add classes in {language}'**
  String playlistAddLanguage(String language);

  /// No description provided for @playlistFirstAgain.
  ///
  /// In en, this message translates to:
  /// **'Play the first playlist again'**
  String get playlistFirstAgain;

  /// No description provided for @playlistAnother.
  ///
  /// In en, this message translates to:
  /// **'Make another'**
  String get playlistAnother;

  /// No description provided for @playlistGoOn.
  ///
  /// In en, this message translates to:
  /// **'Go on, part {number}'**
  String playlistGoOn(int number);

  /// No description provided for @playlistParts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 part} other{{count} parts}}'**
  String playlistParts(int count);

  /// No description provided for @playlistNote.
  ///
  /// In en, this message translates to:
  /// **'AI chose these parts and wrote their titles from its notes. It can be mistaken: the class itself is the authority.'**
  String get playlistNote;

  /// No description provided for @playlistMoreFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing more was found on this so far.} =1{About one more playlist’s worth found so far.} other{About {count} more playlists’ worth found so far.}}'**
  String playlistMoreFound(int count);

  /// No description provided for @playlistOthers.
  ///
  /// In en, this message translates to:
  /// **'Your playlists on this topic'**
  String get playlistOthers;

  /// No description provided for @playlistNumber.
  ///
  /// In en, this message translates to:
  /// **'Playlist {number}'**
  String playlistNumber(int number);

  /// No description provided for @playlistHeard.
  ///
  /// In en, this message translates to:
  /// **'Heard'**
  String get playlistHeard;

  /// No description provided for @playlistPartHeard.
  ///
  /// In en, this message translates to:
  /// **'Heard'**
  String get playlistPartHeard;

  /// No description provided for @playlistPartOf.
  ///
  /// In en, this message translates to:
  /// **'part {number} of {count}'**
  String playlistPartOf(int number, int count);

  /// No description provided for @playlistOpenClass.
  ///
  /// In en, this message translates to:
  /// **'Open the whole class'**
  String get playlistOpenClass;

  /// No description provided for @playlistKeepListening.
  ///
  /// In en, this message translates to:
  /// **'Keep listening to this class'**
  String get playlistKeepListening;

  /// No description provided for @playlistBack.
  ///
  /// In en, this message translates to:
  /// **'Back to {topic}, part {number}'**
  String playlistBack(String topic, int number);

  /// No description provided for @playlistNextPart.
  ///
  /// In en, this message translates to:
  /// **'Next part'**
  String get playlistNextPart;

  /// No description provided for @playlistPreviousPart.
  ///
  /// In en, this message translates to:
  /// **'Previous part'**
  String get playlistPreviousPart;

  /// No description provided for @playlistsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your playlists'**
  String get playlistsTitle;

  /// No description provided for @playlistsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 playlist} other{{count} playlists}}'**
  String playlistsCount(int count);

  /// No description provided for @playlistsFailed.
  ///
  /// In en, this message translates to:
  /// **'Your playlists didn’t load.'**
  String get playlistsFailed;

  /// No description provided for @playlistTopicParsha.
  ///
  /// In en, this message translates to:
  /// **'This week’s parsha'**
  String get playlistTopicParsha;

  /// No description provided for @playlistTopicJoy.
  ///
  /// In en, this message translates to:
  /// **'Joy'**
  String get playlistTopicJoy;

  /// No description provided for @playlistTopicDavening.
  ///
  /// In en, this message translates to:
  /// **'Davening'**
  String get playlistTopicDavening;

  /// No description provided for @playlistTopicTrust.
  ///
  /// In en, this message translates to:
  /// **'Trust in Hashem'**
  String get playlistTopicTrust;

  /// No description provided for @playlistTopicHumility.
  ///
  /// In en, this message translates to:
  /// **'Humility'**
  String get playlistTopicHumility;

  /// No description provided for @playlistDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete this playlist'**
  String get playlistDelete;

  /// No description provided for @playlistDeleteTopic.
  ///
  /// In en, this message translates to:
  /// **'Delete all on this topic'**
  String get playlistDeleteTopic;

  /// No description provided for @playlistDeleteQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete this playlist?'**
  String get playlistDeleteQuestion;

  /// No description provided for @playlistDeleteTopicQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete all your playlists on this topic?'**
  String get playlistDeleteTopicQuestion;

  /// No description provided for @playlistDeleteDetail.
  ///
  /// In en, this message translates to:
  /// **'They will be gone from your account on every device, and a public link to them will stop working.'**
  String get playlistDeleteDetail;

  /// No description provided for @playlistExport.
  ///
  /// In en, this message translates to:
  /// **'Export as a file'**
  String get playlistExport;

  /// No description provided for @playlistShare.
  ///
  /// In en, this message translates to:
  /// **'Share this playlist'**
  String get playlistShare;

  /// No description provided for @playlistShareQuestion.
  ///
  /// In en, this message translates to:
  /// **'Make this playlist public?'**
  String get playlistShareQuestion;

  /// No description provided for @playlistShareDetail.
  ///
  /// In en, this message translates to:
  /// **'Anyone with the link will see the topic and its parts and can play them, without your name. It stays up until you take it down.'**
  String get playlistShareDetail;

  /// No description provided for @playlistSharePrivate.
  ///
  /// In en, this message translates to:
  /// **'If the topic says something private, don’t share it.'**
  String get playlistSharePrivate;

  /// No description provided for @playlistPublic.
  ///
  /// In en, this message translates to:
  /// **'Public: anyone with the link can play it.'**
  String get playlistPublic;

  /// No description provided for @playlistTakeDownQuestion.
  ///
  /// In en, this message translates to:
  /// **'Take this playlist down?'**
  String get playlistTakeDownQuestion;

  /// No description provided for @playlistTakeDownDetail.
  ///
  /// In en, this message translates to:
  /// **'The link will stop working for everyone who has it. The playlist stays yours.'**
  String get playlistTakeDownDetail;

  /// No description provided for @playlistReport.
  ///
  /// In en, this message translates to:
  /// **'Report this playlist'**
  String get playlistReport;

  /// No description provided for @playlistReported.
  ///
  /// In en, this message translates to:
  /// **'Reported. Thank you. We’ll look into it.'**
  String get playlistReported;

  /// No description provided for @playlistRefused.
  ///
  /// In en, this message translates to:
  /// **'A playlist can’t be made on this. Try a topic, such as joy or trust in Hashem.'**
  String get playlistRefused;

  /// No description provided for @playlistHelp.
  ///
  /// In en, this message translates to:
  /// **'If you may be in danger, being hurt, or thinking of ending your life, please get help now: from emergency services, and from someone you trust. For thoughts of suicide call 988 in the US and Canada, or ERAN, 1201, in Israel. You don’t have to be alone with this.'**
  String get playlistHelp;

  /// No description provided for @playlistFailed.
  ///
  /// In en, this message translates to:
  /// **'The playlist wasn’t made. You can try again in a moment.'**
  String get playlistFailed;

  /// No description provided for @playlistBudgetUsedUp.
  ///
  /// In en, this message translates to:
  /// **'Our small budget for AI is used up for now. There can be new topics again from {when}. The playlists you have still play.'**
  String playlistBudgetUsedUp(String when);

  /// No description provided for @playlistYoursUsedUp.
  ///
  /// In en, this message translates to:
  /// **'You have made all your new topics for now. There can be more from {when}.'**
  String playlistYoursUsedUp(String when);

  /// No description provided for @playlistsTab.
  ///
  /// In en, this message translates to:
  /// **'Playlists'**
  String get playlistsTab;

  /// No description provided for @playlistWithAi.
  ///
  /// In en, this message translates to:
  /// **'Make one with AI'**
  String get playlistWithAi;

  /// No description provided for @playlistWithAiHow.
  ///
  /// In en, this message translates to:
  /// **'Name a topic, and AI picks parts of classes on it.'**
  String get playlistWithAiHow;

  /// No description provided for @playlistNeedsAccount.
  ///
  /// In en, this message translates to:
  /// **'You need to sign in for this.'**
  String get playlistNeedsAccount;

  /// No description provided for @playlistOwn.
  ///
  /// In en, this message translates to:
  /// **'Make your own'**
  String get playlistOwn;

  /// No description provided for @playlistOwnHow.
  ///
  /// In en, this message translates to:
  /// **'Pick the classes yourself.'**
  String get playlistOwnHow;

  /// No description provided for @playlistsWithAi.
  ///
  /// In en, this message translates to:
  /// **'Made with AI'**
  String get playlistsWithAi;

  /// No description provided for @playlistsAllOf.
  ///
  /// In en, this message translates to:
  /// **'Show all {count}'**
  String playlistsAllOf(int count);

  /// No description provided for @playlistsOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Kept on this device.'**
  String get playlistsOnDevice;

  /// No description provided for @playlistAiTitle.
  ///
  /// In en, this message translates to:
  /// **'Make a playlist with AI'**
  String get playlistAiTitle;

  /// No description provided for @playlistAbout.
  ///
  /// In en, this message translates to:
  /// **'What would you like to hear about?'**
  String get playlistAbout;

  /// No description provided for @playlistWaiting.
  ///
  /// In en, this message translates to:
  /// **'Choosing parts. This can take a minute, and you can leave this page meanwhile.'**
  String get playlistWaiting;

  /// No description provided for @playlistBusyOn.
  ///
  /// In en, this message translates to:
  /// **'Choosing parts on {topic}…'**
  String playlistBusyOn(String topic);

  /// No description provided for @playlistReady.
  ///
  /// In en, this message translates to:
  /// **'Your playlist on {topic} is ready'**
  String playlistReady(String topic);

  /// No description provided for @playlistAnotherHow.
  ///
  /// In en, this message translates to:
  /// **'Other parts on the same topic. This playlist stays.'**
  String get playlistAnotherHow;

  /// No description provided for @playlistSave.
  ///
  /// In en, this message translates to:
  /// **'Save to your playlists'**
  String get playlistSave;

  /// No description provided for @playlistSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to your playlists'**
  String get playlistSaved;

  /// No description provided for @playlistIsSaved.
  ///
  /// In en, this message translates to:
  /// **'In your playlists'**
  String get playlistIsSaved;

  /// No description provided for @playlistFromSearch.
  ///
  /// In en, this message translates to:
  /// **'Turn this into a playlist'**
  String get playlistFromSearch;

  /// No description provided for @playlistAddTo.
  ///
  /// In en, this message translates to:
  /// **'Add to playlist'**
  String get playlistAddTo;

  /// No description provided for @playlistNew.
  ///
  /// In en, this message translates to:
  /// **'New playlist'**
  String get playlistNew;

  /// No description provided for @playlistCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get playlistCreate;

  /// No description provided for @playlistAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to {name}'**
  String playlistAdded(String name);

  /// No description provided for @playlistAlready.
  ///
  /// In en, this message translates to:
  /// **'Already in {name}'**
  String playlistAlready(String name);

  /// No description provided for @playlistTooMany.
  ///
  /// In en, this message translates to:
  /// **'These are {count} classes, too many to add at once. Choose a smaller part.'**
  String playlistTooMany(int count);

  /// No description provided for @playlistNothingToAdd.
  ///
  /// In en, this message translates to:
  /// **'There are no classes here to add.'**
  String get playlistNothingToAdd;

  /// No description provided for @playlistAddClasses.
  ///
  /// In en, this message translates to:
  /// **'Add classes'**
  String get playlistAddClasses;

  /// No description provided for @playlistOwnEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing is here yet. Open a class, or any page of classes, and tap “Add to playlist”.'**
  String get playlistOwnEmpty;

  /// No description provided for @playlistGoOnAt.
  ///
  /// In en, this message translates to:
  /// **'Go on, {number} of {count}'**
  String playlistGoOnAt(int number, int count);

  /// No description provided for @playlistPlace.
  ///
  /// In en, this message translates to:
  /// **'{number} of {count}'**
  String playlistPlace(int number, int count);

  /// No description provided for @playlistEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get playlistEdit;

  /// No description provided for @playlistEditDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get playlistEditDone;

  /// No description provided for @playlistMove.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get playlistMove;

  /// No description provided for @playlistRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get playlistRemoved;

  /// No description provided for @playlistOwnDeleteDetail.
  ///
  /// In en, this message translates to:
  /// **'The classes themselves stay in the library.'**
  String get playlistOwnDeleteDetail;

  /// No description provided for @playlistGone.
  ///
  /// In en, this message translates to:
  /// **'This playlist was deleted'**
  String get playlistGone;

  /// No description provided for @playlistNotHere.
  ///
  /// In en, this message translates to:
  /// **'This class isn’t in the app.'**
  String get playlistNotHere;

  /// No description provided for @playlistWaitingHere.
  ///
  /// In en, this message translates to:
  /// **'Choosing parts. This can take a minute.'**
  String get playlistWaitingHere;

  /// No description provided for @playlistFromSearchHow.
  ///
  /// In en, this message translates to:
  /// **'AI picks parts of classes on this, to hear one after another. What you typed is sent to Claude, Anthropic’s AI.'**
  String get playlistFromSearchHow;

  /// No description provided for @goalWithAi.
  ///
  /// In en, this message translates to:
  /// **'Make a goal with AI'**
  String get goalWithAi;

  /// No description provided for @goalAiHow.
  ///
  /// In en, this message translates to:
  /// **'Complete classes, in the order to learn them.'**
  String get goalAiHow;

  /// No description provided for @goalAiAbout.
  ///
  /// In en, this message translates to:
  /// **'What do you want to learn about?'**
  String get goalAiAbout;

  /// No description provided for @goalAiLevel.
  ///
  /// In en, this message translates to:
  /// **'What kind of classes?'**
  String get goalAiLevel;

  /// No description provided for @goalAiBeginning.
  ///
  /// In en, this message translates to:
  /// **'Explained from the beginning'**
  String get goalAiBeginning;

  /// No description provided for @goalAiSome.
  ///
  /// In en, this message translates to:
  /// **'For those who know some Chassidus'**
  String get goalAiSome;

  /// No description provided for @goalAiDepth.
  ///
  /// In en, this message translates to:
  /// **'In depth'**
  String get goalAiDepth;

  /// No description provided for @goalAiIn.
  ///
  /// In en, this message translates to:
  /// **'Classes in'**
  String get goalAiIn;

  /// No description provided for @goalAiFind.
  ///
  /// In en, this message translates to:
  /// **'Find classes'**
  String get goalAiFind;

  /// No description provided for @goalAiSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to find classes'**
  String get goalAiSignIn;

  /// No description provided for @goalAiSent.
  ///
  /// In en, this message translates to:
  /// **'AI picks the classes. What you typed is sent to Claude, Anthropic’s AI, with nothing that says who you are.'**
  String get goalAiSent;

  /// No description provided for @goalAiWaiting.
  ///
  /// In en, this message translates to:
  /// **'Looking for classes. This can take a minute, and you can leave this page meanwhile.'**
  String get goalAiWaiting;

  /// No description provided for @goalAiReady.
  ///
  /// In en, this message translates to:
  /// **'Classes on {topic} are ready to look over'**
  String goalAiReady(String topic);

  /// No description provided for @goalAiNote.
  ///
  /// In en, this message translates to:
  /// **'AI chose these classes and wrote the lines about them. It can be mistaken. Untick any you don’t want.'**
  String get goalAiNote;

  /// No description provided for @goalAiChose.
  ///
  /// In en, this message translates to:
  /// **'AI chose these classes.'**
  String get goalAiChose;

  /// No description provided for @goalAiFew.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Only 1 class was found on this in {languages}.} other{Only {count} classes were found on this in {languages}.}} Not all classes can be searched inside yet.'**
  String goalAiFew(int count, String languages);

  /// No description provided for @goalAiNone.
  ///
  /// In en, this message translates to:
  /// **'No classes were found on this in {languages}. Not all classes can be searched inside yet.'**
  String goalAiNone(String languages);

  /// No description provided for @goalAiAlso.
  ///
  /// In en, this message translates to:
  /// **'Also look in {language}'**
  String goalAiAlso(String language);

  /// No description provided for @goalAiHarder.
  ///
  /// In en, this message translates to:
  /// **'Look for harder classes'**
  String get goalAiHarder;

  /// No description provided for @goalAiEasier.
  ///
  /// In en, this message translates to:
  /// **'Look for easier classes'**
  String get goalAiEasier;

  /// No description provided for @goalAiChange.
  ///
  /// In en, this message translates to:
  /// **'Change what I asked'**
  String get goalAiChange;

  /// No description provided for @goalAiReport.
  ///
  /// In en, this message translates to:
  /// **'Report these classes'**
  String get goalAiReport;

  /// No description provided for @goalAiRefused.
  ///
  /// In en, this message translates to:
  /// **'A goal can’t be made on this. Try a topic, such as joy or trust in Hashem.'**
  String get goalAiRefused;

  /// No description provided for @goalAiFailed.
  ///
  /// In en, this message translates to:
  /// **'No classes were chosen. You can try again in a moment.'**
  String get goalAiFailed;

  /// No description provided for @goalAiBudgetUsedUp.
  ///
  /// In en, this message translates to:
  /// **'Our small budget for AI is used up for now. You can try again from {when}. You can also set a goal from any page of classes.'**
  String goalAiBudgetUsedUp(String when);

  /// No description provided for @goalAiYoursUsedUp.
  ///
  /// In en, this message translates to:
  /// **'You have used your AI goals for now. There can be more from {when}. You can also set a goal from any page of classes.'**
  String goalAiYoursUsedUp(String when);

  /// No description provided for @goalItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String goalItems(int count);

  /// No description provided for @goalItemsDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String goalItemsDone(int done, int total);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'he'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'he':
      return AppLocalizationsHe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
