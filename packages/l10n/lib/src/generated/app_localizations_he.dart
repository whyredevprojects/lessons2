// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hebrew (`he`).
class AppLocalizationsHe extends AppLocalizations {
  AppLocalizationsHe([String locale = 'he']) : super(locale);

  @override
  String get cancel => 'ביטול';

  @override
  String get close => 'סגירה';

  @override
  String get remove => 'הסרה';

  @override
  String get retry => 'ניסיון נוסף';

  @override
  String get more => 'עוד';

  @override
  String get play => 'ניגון';

  @override
  String get pause => 'השהיה';

  @override
  String get stop => 'עצירה';

  @override
  String get back10 => '10 שניות אחורה';

  @override
  String get forward10 => '10 שניות קדימה';

  @override
  String get home => 'ראשי';

  @override
  String get classes => 'שיעורים';

  @override
  String get text => 'הספר';

  @override
  String get library => 'ספרים';

  @override
  String get favorites => 'מועדפים';

  @override
  String get downloads => 'הורדות';

  @override
  String get settings => 'הגדרות';

  @override
  String get about => 'אודות';

  @override
  String get contents => 'תוכן העניינים';

  @override
  String get download => 'הורדה';

  @override
  String get downloaded => 'ירד למכשיר';

  @override
  String get downloading => 'בהורדה';

  @override
  String get wifiOnly => 'ב־Wi-Fi בלבד';

  @override
  String get automaticDownloads => 'הורדה אוטומטית';

  @override
  String get appLanguage => 'שפת האפליקציה';

  @override
  String get deviceLanguage => 'שפת המכשיר';

  @override
  String get classLanguages => 'שפות השיעורים';

  @override
  String classesOnlyIn(String languages) {
    return 'רק שיעורים ב$languages';
  }

  @override
  String get languageStaysOn => 'לפחות שפה אחת נשארת מסומנת.';

  @override
  String noLanguageShown(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString הקלטות ללא שפה, כגון ניגונים, מוצגות תמיד.',
      one: 'הקלטה אחת ללא שפה מוצגת תמיד.',
    );
    return '$_temp0';
  }

  @override
  String get languageEnglish => 'אנגלית';

  @override
  String get languageHebrew => 'עברית';

  @override
  String get languageYiddish => 'יידיש';

  @override
  String get listening => 'האזנה';

  @override
  String get browse => 'עיון';

  @override
  String get autoplay => 'ניגון רצוף';

  @override
  String get autoplayDetail => 'בסיום שיעור מתנגן השיעור הבא';

  @override
  String minutes(int minutes) {
    return '$minutes דק׳';
  }

  @override
  String hours(int hours) {
    return '$hours שע׳';
  }

  @override
  String hoursMinutes(int hours, int minutes) {
    return '$hours שע׳ $minutes דק׳';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes דק׳';
  }

  @override
  String hoursShort(int hours) {
    return '$hours שע׳';
  }

  @override
  String hoursMinutesShort(int hours, int minutes) {
    return '$hours שע׳ $minutes דק׳';
  }

  @override
  String classCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString שיעורים',
      two: 'שני שיעורים',
      one: 'שיעור אחד',
    );
    return '$_temp0';
  }

  @override
  String get noClasses => 'אין שיעורים';

  @override
  String chapterCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString פרקים',
      two: 'שני פרקים',
      one: 'פרק אחד',
    );
    return '$_temp0';
  }

  @override
  String partCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString חלקים',
      two: 'שני חלקים',
      one: 'חלק אחד',
    );
    return '$_temp0';
  }

  @override
  String partCountMore(String parts, int more) {
    return '$parts · ועוד $more';
  }

  @override
  String get loadingCompletion => 'טעינת מצב ההשלמה';

  @override
  String get markIncomplete => 'סימון כלא הושלם';

  @override
  String get markComplete => 'סימון כהושלם';

  @override
  String get resources => 'קישורים';

  @override
  String get autoDownloadIntro =>
      'השיעורים שמאזינים להם, ואלה שאחריהם, נשמרים במכשיר כדי שיתנגנו גם ללא חיבור. הם אינם מופיעים בהורדות, והישנים מוסרים כדי לפנות מקום.';

  @override
  String get autoDownloadDetail =>
      'אחרי 25 שניות של שיעור, הוא והבאים אחריו נשמרים';

  @override
  String get downloadAhead => 'הורדה מראש';

  @override
  String downloadAheadValue(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString שיעורים אחרי השיעור המתנגן',
      two: 'שני שיעורים אחרי השיעור המתנגן',
      one: 'שיעור אחד אחרי השיעור המתנגן',
      zero: 'רק השיעור המתנגן',
    );
    return '$_temp0';
  }

  @override
  String get keepUpTo => 'מספר מרבי לשמירה';

  @override
  String keepUpToValue(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString שיעורים',
      two: 'שני שיעורים',
    );
    return '$_temp0; הישנים מוסרים תחילה';
  }

  @override
  String get wifiOnlyDetail => 'ההורדה האוטומטית ממתינה לחיבור Wi-Fi';

  @override
  String removeAutoDownloads(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'הסרת ההורדות האוטומטיות ($countString)';
  }

  @override
  String get ownDownloadsKept =>
      'שיעורים שהורדו ידנית לעולם אינם מוסרים אוטומטית.';

  @override
  String get recentlyPlayed => 'הושמעו לאחרונה';

  @override
  String get viewAll => 'הצגת הכול';

  @override
  String get noFavorites => 'אין עדיין מועדפים';

  @override
  String get noFavoritesDetail => 'שיעורים וסדרות שסומנו בלב יופיעו כאן.';

  @override
  String get exploreLibrary => 'לספריית השיעורים';

  @override
  String get noContent => 'אין תוכן זמין';

  @override
  String get noRecents => 'אין שיעורים אחרונים';

  @override
  String get noRecentsDetail => 'שיעורים שיושמעו יופיעו כאן.';

  @override
  String get justNow => 'זה עתה';

  @override
  String minutesAgo(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'לפני $countString דקות',
      two: 'לפני שתי דקות',
      one: 'לפני דקה',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'לפני $countString שעות',
      two: 'לפני שעתיים',
      one: 'לפני שעה',
    );
    return '$_temp0';
  }

  @override
  String get yesterday => 'אתמול';

  @override
  String daysAgo(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'לפני $countString ימים',
      two: 'לפני יומיים',
      one: 'לפני יום',
    );
    return '$_temp0';
  }

  @override
  String weeksAgo(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'לפני $countString שבועות',
      two: 'לפני שבועיים',
      one: 'לפני שבוע',
    );
    return '$_temp0';
  }

  @override
  String get backToNowPlaying => 'חזרה לשיעור המתנגן';

  @override
  String get nowPlaying => 'מתנגן כעת';

  @override
  String moreItems(String label, int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$label, $countString פריטים',
      two: '$label, שני פריטים',
      one: '$label, פריט אחד',
    );
    return '$_temp0';
  }

  @override
  String get extraNotice =>
      'פריט זה מופיע תחת ״עוד״: הוא זמין, אך אינו חלק מהרשימה הראשית.';

  @override
  String get somethingWrong => 'אירעה שגיאה';

  @override
  String downloadItem(String title) {
    return 'הורדה: $title';
  }

  @override
  String cancelDownloadItem(String title, int percent) {
    return 'ביטול ההורדה: $title ($percent%)';
  }

  @override
  String cancelDownloadPercent(int percent) {
    return 'ביטול ההורדה ($percent%)';
  }

  @override
  String downloadedItem(String title) {
    return 'ירד למכשיר: $title';
  }

  @override
  String get removeDownload => 'הסרת ההורדה';

  @override
  String get cancelDownload => 'ביטול ההורדה';

  @override
  String nowTopic(String topic) {
    return 'כעת: $topic';
  }

  @override
  String get topics => 'נושאים';

  @override
  String get playbackSpeed => 'מהירות הניגון';

  @override
  String downloadNext(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'הורדת $countString הבאים';
  }

  @override
  String get downloadAll => 'הורדת הכול';

  @override
  String downloadMore(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'הורדת $countString נוספים',
      one: 'הורדת שיעור נוסף',
    );
    return '$_temp0';
  }

  @override
  String downloadingOf(int done, int total) {
    return 'בהורדה… ירדו $done מתוך $total';
  }

  @override
  String allDownloaded(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'כל $total השיעורים ירדו',
      two: 'שני השיעורים ירדו',
    );
    return '$_temp0';
  }

  @override
  String downloadedOf(int done, int total) {
    return 'ירדו $done מתוך $total';
  }

  @override
  String aboutLength(String length) {
    return 'כ־$length';
  }

  @override
  String removeAllCount(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'הסרת כל $total',
      two: 'הסרת שניהם',
    );
    return '$_temp0';
  }

  @override
  String get pageNotFound => 'הדף לא נמצא';

  @override
  String get offState => 'כבוי';

  @override
  String get onState => 'פועל';

  @override
  String aheadCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString מראש';
  }

  @override
  String keepsUpTo(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'שמירה של עד $countString';
  }

  @override
  String get removeFromFavorites => 'הסרה מהמועדפים';

  @override
  String get removeFromRecents => 'הסרה מהאחרונים';

  @override
  String classesInSeries(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString שיעורים בסדרה זו',
      two: 'שני שיעורים בסדרה זו',
      one: 'שיעור אחד בסדרה זו',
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
      other: '$countString שיעורים מופיעים כאן',
      two: 'שני שיעורים מופיעים כאן',
      one: 'שיעור אחד מופיע כאן',
    );
    return '$_temp0';
  }

  @override
  String error(String error) {
    return 'שגיאה: $error';
  }

  @override
  String get downloadLocation => 'מיקום ההורדות';

  @override
  String get appStorage => 'אחסון האפליקציה (ברירת מחדל)';

  @override
  String get pickedFolder => 'התיקייה שנבחרה';

  @override
  String get pickFolderDetail =>
      'בחירת תיקייה תציג את ההורדות באפליקציית הקבצים. השינוי חל על הורדות עתידיות בלבד.';

  @override
  String get futureDownloadsOnly => 'השינוי חל על הורדות עתידיות בלבד.';

  @override
  String get change => 'שינוי';

  @override
  String get useAppStorage => 'שימוש באחסון האפליקציה';

  @override
  String downloadingCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'בהורדה ($countString)';
  }

  @override
  String get cancelAll => 'ביטול הכול';

  @override
  String get noDownloads => 'אין עדיין הורדות.';

  @override
  String get deleteAll => 'מחיקת הכול';

  @override
  String privacyPolicy(String address) {
    return 'מדיניות פרטיות: $address';
  }

  @override
  String get feedbackTitle => 'משוב';

  @override
  String get feedbackDetail => 'רעיון, טעות, משהו שלא עובד: נשמח לשמוע.';

  @override
  String feedbackWrite(String address) {
    return 'לכתוב אל $address';
  }

  @override
  String get emailCopied => 'לא נפתחה אפליקציית דוא״ל. הכתובת הועתקה.';

  @override
  String get moreAiTitle => 'רוצים עוד?';

  @override
  String get moreAiDetail =>
      'אנו שוקלים להציע שימוש נוסף ב־AI בתשלום. זה עדיין לא קיים, אבל אם יהיו מספיק מעוניינים, נבנה את זה. מעוניינים? נשמח לדעת.';

  @override
  String moreAiWrite(String address) {
    return 'לכתוב אל $address';
  }

  @override
  String get setStartScreen => 'קביעת מסך הפתיחה';

  @override
  String openAppTo(String label) {
    return 'לפתוח את האפליקציה תמיד במסך ״$label״?';
  }

  @override
  String get setAction => 'אישור';

  @override
  String get downloadNotOriginal =>
      'השיעור שהורד אינו בגרסה המקורית. כדי להחליף, יש להסיר אותו ולהוריד מחדש.';

  @override
  String get downloadIsOriginal =>
      'השיעור שהורד הוא בגרסה המקורית. כדי להחליף, יש להסיר אותו ולהוריד מחדש.';

  @override
  String get listenToIt => 'האזנה לגרסה זו';

  @override
  String get listenToOriginal => 'האזנה לגרסה המקורית';

  @override
  String downloadsInProgress(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'הורדות ($countString בתהליך)';
  }

  @override
  String downloadClassesQuestion(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'להוריד $countString שיעורים?',
      two: 'להוריד שני שיעורים?',
      one: 'להוריד שיעור אחד?',
    );
    return '$_temp0';
  }

  @override
  String downloadCapped(int pending, int batch) {
    return '$pending שיעורים כאן עדיין לא ירדו. כעת יורדו $batch הראשונים; את השאר אפשר להוריד לאחר מכן.';
  }

  @override
  String aboutAudio(String length) {
    return 'משך ההאזנה: כ־$length.';
  }

  @override
  String downloadingClasses(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString שיעורים בהורדה',
      two: 'שני שיעורים בהורדה',
      one: 'שיעור אחד בהורדה',
    );
    return '$_temp0';
  }

  @override
  String get view => 'הצגה';

  @override
  String removeDownloadsQuestion(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'להסיר $countString הורדות?',
      two: 'להסיר שתי הורדות?',
      one: 'להסיר הורדה אחת?',
    );
    return '$_temp0';
  }

  @override
  String get removeDownloadsDetail =>
      'הקבצים יימחקו מהמכשיר. עדיין אפשר להאזין לשיעורים דרך הרשת, או להוריד אותם שוב.';

  @override
  String get playbackFailed => 'הניגון נכשל. אפשר לנסות שוב.';

  @override
  String get summary => 'תמצית';

  @override
  String get notesChapters => 'חלקים';

  @override
  String get writeup => 'עיבוד כתוב';

  @override
  String get notesLanguage => 'שפת הסיכומים';

  @override
  String get playFromHere => 'ניגון מכאן';

  @override
  String chapterNumber(int number) {
    return 'פרק $number';
  }

  @override
  String get chooseShiur => 'בחירת שיעור';

  @override
  String shiurCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count שיעורים',
      two: 'שני שיעורים',
      one: 'שיעור אחד',
    );
    return '$_temp0';
  }

  @override
  String partsOnChapter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count חלקים',
      two: 'שני חלקים',
      one: 'חלק אחד',
    );
    return '$_temp0';
  }

  @override
  String partNumber(String number) {
    return 'חלק $number';
  }

  @override
  String get notWholeText => 'לא כל הטקסט';

  @override
  String get noFollowAlong => 'ללא מעקב בטקסט';

  @override
  String get startShiur => 'התחלה';

  @override
  String get continueShiur => 'המשך';

  @override
  String continueShiurFrom(String time) {
    return 'המשך מ־$time';
  }

  @override
  String get anotherShiur => 'שיעור אחר';

  @override
  String get noneOnLine => 'השיעור שנבחר אינו קורא שורה זו';

  @override
  String get noneOnChapter => 'השיעור שנבחר אינו על פרק זה';

  @override
  String playingInstead(String reason, String playing) {
    return '$reason; מתנגן: $playing.';
  }

  @override
  String get smallerText => 'הקטנת הטקסט';

  @override
  String get largerText => 'הגדלת הטקסט';

  @override
  String get themeAuto => 'אוטומטי';

  @override
  String get themeLight => 'בהיר';

  @override
  String get themePaper => 'נייר';

  @override
  String get themeDark => 'כהה';

  @override
  String get themeAutoDetail => 'מראה אוטומטי, לפי המכשיר';

  @override
  String themeNamed(String name) {
    return 'מראה $name';
  }

  @override
  String get readingOptions => 'אפשרויות קריאה';

  @override
  String get startOfClass => 'תחילת השיעור';

  @override
  String get startOfChapterInClass => 'תחילת הפרק בשיעור';

  @override
  String startLabel(String start, String time, String before) {
    return '$start · $time לפני $before';
  }

  @override
  String get thisLine => 'שורה זו';

  @override
  String get thisBlock => 'קטע זה';

  @override
  String get playClassFromLine => 'ניגון השיעור משורה זו';

  @override
  String get playFromLine => 'ניגון משורה זו';

  @override
  String playFromLineHint(String hint) {
    return 'ניגון משורה זו ($hint)';
  }

  @override
  String get follow => 'מעקב';

  @override
  String get followDetail =>
      'מעקב: הדגשה וגלילה לשורה הנלמדת; לחיצה על שורה מנגנת אותה';

  @override
  String get partsOfShiur => 'חלקי השיעור';

  @override
  String get continueReading => 'המשך קריאה';

  @override
  String get nowListening => 'מתנגן';

  @override
  String get nowPaused => 'מושהה';

  @override
  String get continueListening => 'המשך האזנה';

  @override
  String get finishedClass => 'הסתיים';

  @override
  String get recentlyRead => 'נקראו לאחרונה';

  @override
  String recentlyReadIn(String part) {
    return 'נקראו לאחרונה · $part';
  }

  @override
  String get recentlyListened => 'הושמעו לאחרונה';

  @override
  String recentlyListenedIn(String part) {
    return 'הושמעו לאחרונה · $part';
  }

  @override
  String moreOf(String what) {
    return 'עוד: $what';
  }

  @override
  String percentHeard(int percent) {
    return 'הושמעו $percent%';
  }

  @override
  String get hideSections => 'הסתרת החלקים';

  @override
  String get showSections => 'הצגת החלקים';

  @override
  String get classUnavailable => 'השיעור אינו זמין כעת.';

  @override
  String allClassesOnChapter(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'כל $countString השיעורים על פרק זה',
      two: 'שני השיעורים על פרק זה',
      one: 'השיעור על פרק זה',
    );
    return '$_temp0';
  }

  @override
  String get noChapters => 'אין עדיין פרקים בספר זה';

  @override
  String get classesBeside => 'שיעורים על מה שלפני או אחרי, שנכנסים גם לכאן';

  @override
  String classLaterHere(String chapter, String time) {
    return '$chapter, וכאן מ־$time';
  }

  @override
  String classUntilHere(String time, String chapter) {
    return 'כאן עד $time, ואחר כך $chapter';
  }

  @override
  String fromStartOfClass(String time) {
    return 'מתחילת השיעור ($time קודם לכן)';
  }

  @override
  String fromStartOfChapter(String time) {
    return 'מתחילת הפרק בשיעור ($time קודם לכן)';
  }

  @override
  String playFrom(String time) {
    return 'ניגון מ־$time';
  }

  @override
  String get notInLibrary => 'לא נמצא בספרייה';

  @override
  String get sectionHeadings => 'כותרות החלקים';

  @override
  String get studyGuide => 'מדריך לימוד';

  @override
  String get reading => 'קריאה';

  @override
  String get studyGuides => 'מדריכי לימוד';

  @override
  String get studyGuidesDetail => 'הסבר השיעור לצד הטקסט, היכן שיש.';

  @override
  String get studyGuidesWithTranslation =>
      'תרגום והסבר של השיעור לצד הטקסט, היכן שיש.';

  @override
  String get noGuideForClass => 'אין מדריך לימוד לשיעור זה; מוצג הטקסט';

  @override
  String get studyGuideView => 'תצוגת מדריך הלימוד';

  @override
  String get translationInGuide => 'תרגום במדריך הלימוד';

  @override
  String get translationInGuideDetail =>
      'תרגום הקטעים לאנגלית, ביטוי אחר ביטוי.';

  @override
  String get scrollTogetherDetail => 'גלילת האחד מביאה את השני לאותו קטע.';

  @override
  String get guideTranslationBeside => 'תרגום והסבר של השיעור, לצד הטקסט.';

  @override
  String get guideTranslationUnder => 'תרגום והסבר של השיעור, מתחת לטקסט.';

  @override
  String get guideExplanationBeside => 'הסבר של השיעור, לצד הטקסט.';

  @override
  String get guideExplanationUnder => 'הסבר של השיעור, מתחת לטקסט.';

  @override
  String get needsConnection => 'בפעם הראשונה נדרש חיבור לרשת.';

  @override
  String get checkingGuide => 'בדיקה אם יש מדריך לימוד…';

  @override
  String get noGuideOnChapter => 'אין מדריך לימוד לאף אחד מהשיעורים על פרק זה.';

  @override
  String classesNotice(int count, String numbers, String notice) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'שיעורים $numbers: $notice',
      one: 'שיעור $numbers: $notice',
    );
    return '$_temp0';
  }

  @override
  String get guideOnlySome =>
      'רק לשיעורים שיש להם מדריך לימוד. לאחר ההפעלה הוא יוצג בניגון שיעור כזה.';

  @override
  String guideOnlySomeList(String list) {
    return 'רק לשיעורים שיש להם מדריך לימוד ($list). לאחר ההפעלה הוא יוצג בניגון שיעור כזה.';
  }

  @override
  String seriesChapters(String series, int count, String ranges) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$series: פרקים $ranges',
      one: '$series: פרק $ranges',
    );
    return '$_temp0';
  }

  @override
  String continuesInChapter(int number) {
    return 'פרק $number';
  }

  @override
  String classOrdinalAt(int ordinal, String time) {
    return 'שיעור $ordinal · $time';
  }

  @override
  String classOrdinal(int ordinal) {
    return 'שיעור $ordinal';
  }

  @override
  String get section => 'חלק';

  @override
  String playThis(String what, String time) {
    return 'ניגון: $what, מ־$time';
  }

  @override
  String playThisClass(String what, int ordinal, String time) {
    return 'ניגון: $what, שיעור $ordinal, מ־$time';
  }

  @override
  String get showInGuide => 'הצגה במדריך';

  @override
  String get translation => 'תרגום';

  @override
  String get nowReading => 'נקרא כעת';

  @override
  String get showInTheText => 'הצגה בטקסט';

  @override
  String get keepTogether => 'גלילה משותפת לטקסט ולמדריך';

  @override
  String textPercent(int percent) {
    return 'טקסט $percent%';
  }

  @override
  String get dividerLabel => 'מפריד בין הטקסט למדריך הלימוד';

  @override
  String get aiDraft => 'טיוטת AI';

  @override
  String get draft => 'טיוטה';

  @override
  String get editedAiDraft => 'טיוטת AI ערוכה';

  @override
  String get edited => 'ערוך';

  @override
  String get reviewed => 'נבדק';

  @override
  String get notReviewed => 'לא נבדק';

  @override
  String get textChanged => 'טקסט הפרק השתנה מאז שנכתב מדריך זה.';

  @override
  String get chapterOverview => 'סקירת הפרק';

  @override
  String get hearSumUp => 'התמצית בקולו';

  @override
  String playSection(String time) {
    return 'ניגון חלק זה מ־$time';
  }

  @override
  String playSectionClass(String ordinal, String time) {
    return 'ניגון חלק זה, שיעור $ordinal, מ־$time';
  }

  @override
  String get inShort => 'בקצרה:';

  @override
  String get beingRead => 'נקרא כעת';

  @override
  String get showInText => 'הצגה בטקסט';

  @override
  String get noClassCovers => 'אין הקלטת שיעור על קטע זה';

  @override
  String get open => 'פתיחה';

  @override
  String openContentsOf(String title) {
    return '$title, פתיחת תוכן העניינים';
  }

  @override
  String get foldSection => 'קיפול החלק';

  @override
  String classContinuesIn(String chapter) {
    return 'המשך השיעור: $chapter';
  }

  @override
  String get kindExplanation => 'הסבר';

  @override
  String get kindMashal => 'משל';

  @override
  String get kindKeypoint => 'נקודה מרכזית';

  @override
  String get kindQuestion => 'שאלה';

  @override
  String get kindStory => 'סיפור';

  @override
  String get kindAvodah => 'למעשה';

  @override
  String get kindAside => 'הערת אגב';

  @override
  String get kindDigression => 'סטייה מהנושא';

  @override
  String get kindRecap => 'חזרה';

  @override
  String get keypointLead => 'נקודה מרכזית:';

  @override
  String get avodahLead => 'למעשה:';

  @override
  String get showDigression => 'הצגת הסטייה מהנושא';

  @override
  String get foldDigression => 'קיפול הסטייה מהנושא';

  @override
  String wordCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString מילים',
      two: 'שתי מילים',
      one: 'מילה אחת',
    );
    return '$_temp0';
  }

  @override
  String get questionStudent => 'שאלה (של תלמיד): ';

  @override
  String get questionTeacher => 'שאלה (של מגיד השיעור): ';

  @override
  String get questionPlain => 'שאלה: ';

  @override
  String get caveatAll => 'שיעורים שבתת־חלקים, בסדרות ותחת ״עוד״ אינם נכללים.';

  @override
  String get caveatNested => 'שיעורים שבתת־חלקים ובסדרות אינם נכללים.';

  @override
  String get caveatMore => 'שיעורים שתחת ״עוד״ אינם נכללים.';

  @override
  String get downloadsNotStarted => 'לא ניתן היה להתחיל את ההורדות';

  @override
  String get downloadNotStarted => 'לא ניתן היה להוריד את השיעור';

  @override
  String megabytes(String size) {
    return '$size מ״ב';
  }

  @override
  String playClassFrom(String ordinal, String time) {
    return 'ניגון שיעור $ordinal מ־$time';
  }

  @override
  String get goals => 'יעדים';

  @override
  String get noGoals => 'אין עדיין יעדים';

  @override
  String get noGoalsDetail =>
      'אפשר לקבוע יעד: בכל דבר שרוצים ללמוד יש כפתור ״קביעה כיעד״.';

  @override
  String get browseClasses => 'לשיעורים';

  @override
  String get browseText => 'לספרים';

  @override
  String get setAsGoal => 'קביעה כיעד';

  @override
  String get yourGoal => 'יעד שלך';

  @override
  String get addToGoal => 'הוספה ליעד';

  @override
  String get setAGoal => 'קביעת יעד';

  @override
  String get goalName => 'שם';

  @override
  String get setGoal => 'קביעה';

  @override
  String get orAddToGoal => 'או הוספה ליעד קיים';

  @override
  String classesDoneAlready(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString מאלה כבר הושמעו, והם נחשבים כגמורים.',
      two: 'שניים מאלה כבר הושמעו, והם נחשבים כגמורים.',
      one: 'אחד מאלה כבר הושמע, והוא נחשב כגמור.',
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
      other: '$countString מאלה כבר גמורים.',
      two: 'שניים מאלה כבר גמורים.',
      one: 'אחד מאלה כבר גמור.',
    );
    return '$_temp0';
  }

  @override
  String get bigGoal => 'זה יעד גדול. אפשר גם להתחיל בחלק ממנו.';

  @override
  String get nothingForGoal => 'אין כאן מה לקבוע כיעד.';

  @override
  String get goalSet => 'היעד נקבע';

  @override
  String addedToGoal(String name) {
    return 'נוסף ליעד $name';
  }

  @override
  String alreadyInGoal(String name) {
    return 'כבר נמצא ביעד $name';
  }

  @override
  String get resumeGoal => 'המשך';

  @override
  String get startGoal => 'התחלה';

  @override
  String get listen => 'האזנה';

  @override
  String nextInGoal(String title) {
    return 'הבא: $title';
  }

  @override
  String timeLeft(String time) {
    return 'נותרו $time';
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
      other: '$totalString שיעורים',
      two: 'שני שיעורים',
      one: 'שיעור אחד',
    );
    return '$doneString מתוך $_temp0';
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
      other: '$totalString פרקים',
      two: 'שני פרקים',
      one: 'פרק אחד',
    );
    return '$doneString מתוך $_temp0';
  }

  @override
  String heardLately(String time) {
    return '$time הושמעו בשבעת הימים האחרונים';
  }

  @override
  String chaptersLately(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString פרקים',
      two: 'שני פרקים',
      one: 'פרק אחד',
    );
    return '$_temp0 בשבעת הימים האחרונים';
  }

  @override
  String classesLeft(String time) {
    return 'נותרו כ־$time של שיעורים';
  }

  @override
  String classesLeftOn(String time, int count, int total) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'נותרו כ־$time של שיעורים, על $countString מתוך $totalString פרקים';
  }

  @override
  String goalFinished(String name) {
    return 'סיימת את $name!';
  }

  @override
  String finishedOn(String date) {
    return 'הסתיים ב־$date';
  }

  @override
  String get finishedGoals => 'יעדים שהושלמו';

  @override
  String get renameGoal => 'שינוי שם';

  @override
  String get save => 'שמירה';

  @override
  String get deleteGoal => 'מחיקת היעד';

  @override
  String get deleteGoalQuestion => 'למחוק את היעד?';

  @override
  String get deleteGoalDetail => 'מה שסומן או הושמע יישאר מסומן.';

  @override
  String get delete => 'מחיקה';

  @override
  String get goalGone => 'היעד נמחק';

  @override
  String get removeFromGoal => 'הסרה מהיעד';

  @override
  String get doneUpToHere => 'גמור עד כאן';

  @override
  String get markDone => 'סימון כגמור';

  @override
  String get doneWord => 'גמור';

  @override
  String get undo => 'ביטול';

  @override
  String get markChapterDone => 'סימון הפרק כגמור';

  @override
  String doneInGoal(String progress, String name) {
    return '$progress ביעד $name';
  }

  @override
  String get seeGoal => 'ליעד';

  @override
  String get heardOnChapter => 'השיעור על פרק זה כבר הושמע. האם הפרק גמור?';

  @override
  String get noPreference => 'ללא העדפה';

  @override
  String onChapters(int count, int total) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'על $countString מתוך $totalString פרקים';
  }

  @override
  String get notAvailableAnyMore => 'אינו עוד בספרייה';

  @override
  String get select => 'בחירה';

  @override
  String selectedCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString נבחרו';
  }

  @override
  String get addToFavorites => 'הוספה למועדפים';

  @override
  String get moreActions => 'פעולות נוספות';

  @override
  String get account => 'חשבון';

  @override
  String get accountSignIn => 'כניסה לחשבון';

  @override
  String get accountSignInDetail => 'לא חובה. היעדים שלך בכל המכשירים';

  @override
  String get accountSignInAgain => 'כניסה מחדש';

  @override
  String get accountGoalsLine => 'היעדים האלה שמורים במכשיר זה בלבד.';

  @override
  String get accountGoalsLineDismiss => 'לא להציג שוב';

  @override
  String get accountHaveGoals => 'יש יעדים במכשיר אחר? כניסה לחשבון';

  @override
  String accountIntro(String app) {
    return 'הכניסה אל $app היא בחשבון Torah Learning Tools. נשלח קוד באימייל, ואין צורך בסיסמה.';
  }

  @override
  String get accountOptional => 'כל האפליקציה פועלת גם בלי חשבון.';

  @override
  String get accountEmail => 'כתובת אימייל';

  @override
  String get accountEmailInvalid =>
      'יש לבדוק את הכתובת. היא צריכה להיראות כך: name@example.com.';

  @override
  String accountDidYouMean(String email) {
    return 'האם הכוונה לכתובת $email?';
  }

  @override
  String get accountSendCode => 'שליחת קוד באימייל';

  @override
  String get accountSending => 'בשליחה…';

  @override
  String get accountOffline => 'אין חיבור לרשת. אפשר לנסות שוב לאחר התחברות.';

  @override
  String accountWaitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'היו יותר מדי ניסיונות. יש להמתין $count דקות.',
      two: 'היו יותר מדי ניסיונות. יש להמתין שתי דקות.',
      one: 'היו יותר מדי ניסיונות. יש להמתין דקה.',
    );
    return '$_temp0';
  }

  @override
  String get accountSendFailed =>
      'לא ניתן היה לשלוח את האימייל. אפשר לנסות שוב בעוד כמה דקות.';

  @override
  String get accountError => 'אירעה שגיאה. אפשר לנסות שוב.';

  @override
  String get accountCheckEmail => 'הקוד נשלח באימייל';

  @override
  String get accountCodeSentTo => 'קוד בן 6 ספרות נשלח אל:';

  @override
  String get accountChangeEmail => 'שינוי הכתובת';

  @override
  String get accountCode => 'קוד בן 6 ספרות';

  @override
  String get accountCodeHelp =>
      'אפשר לקרוא את האימייל בכל מכשיר, ולהקליד כאן את הקוד. אם הוא לא הגיע, כדאי לבדוק בדואר הזבל.';

  @override
  String get accountCodeHelpLink =>
      'אפשר ללחוץ על הכפתור שבאימייל במכשיר זה, או להקליד כאן את הקוד. אם האימייל לא הגיע, כדאי לבדוק בדואר הזבל.';

  @override
  String get accountLinkQuestion => 'להיכנס לחשבון במכשיר זה?';

  @override
  String get accountLinkSwitch =>
      'כתובת אחרת מחוברת כעת. הפעולה תנתק את החשבון הזה:';

  @override
  String get accountLinkDead =>
      'תוקף הקישור פג, או שכבר נעשה בו שימוש. אפשר להשתמש באימייל האחרון שנשלח, או לקבל קוד חדש.';

  @override
  String get accountSigningIn => 'הכניסה מתבצעת…';

  @override
  String get accountContinue => 'המשך';

  @override
  String get accountChecking => 'בבדיקה…';

  @override
  String accountCodeWrong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'הקוד אינו נכון. נותרו $count ניסיונות.',
      two: 'הקוד אינו נכון. נותרו שני ניסיונות.',
      one: 'הקוד אינו נכון. נותר ניסיון אחד.',
    );
    return '$_temp0';
  }

  @override
  String get accountCodeLocked =>
      'הוקלדו יותר מדי קודים שגויים. כדי להמשיך יש לקבל קוד חדש.';

  @override
  String get accountCodeExpired => 'תוקף הקוד פג. כדי להמשיך יש לקבל קוד חדש.';

  @override
  String get accountSendAgain => 'שליחה חוזרת';

  @override
  String accountSendAgainIn(int seconds) {
    return 'שליחה חוזרת (בעוד $seconds שנ׳)';
  }

  @override
  String get accountSendNewCode => 'שליחת קוד חדש';

  @override
  String get accountSentAgain => 'נשלח שוב. הקוד בכל אחת מההודעות תקף.';

  @override
  String accountSignedInAs(String email) {
    return 'הכניסה הושלמה: $email';
  }

  @override
  String get accountAddQuestion => 'להוסיף לחשבון את מה ששמור במכשיר?';

  @override
  String get accountAddDetail =>
      'אם הדברים שייכים למישהו אחר, יש לבחור ״לא עכשיו״. לאחר ההוספה אי אפשר להפריד ביניהם.\n\nבבחירה ב״לא עכשיו״ הדברים יישארו במכשיר, אך לא יוצגו עד ליציאה מהחשבון. אפשר להוסיף אותם מאוחר יותר בדף החשבון.';

  @override
  String accountAddCounts(String items) {
    return 'במכשיר זה: $items';
  }

  @override
  String accountCountGoals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count יעדים',
      two: 'שני יעדים',
      one: 'יעד אחד',
    );
    return '$_temp0';
  }

  @override
  String accountCountDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count שסומנו כגמורים',
      two: 'שניים שסומנו כגמורים',
      one: 'אחד שסומן כגמור',
    );
    return '$_temp0';
  }

  @override
  String accountCountFavorites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count מועדפים',
      two: 'שני מועדפים',
      one: 'מועדף אחד',
    );
    return '$_temp0';
  }

  @override
  String get accountCountListening => 'היסטוריית האזנה';

  @override
  String get accountAdd => 'הוספה לחשבון';

  @override
  String get accountNotNow => 'לא עכשיו';

  @override
  String get accountAddDeviceData => 'הוספת מה ששמור במכשיר';

  @override
  String get accountSameEverywhere =>
      'חשבון Torah Learning Tools. הוא פועל גם באפליקציות Chassidus Archive, Emunas ו־Shaar HaYichud. לכל אפליקציה יעדים משלה.';

  @override
  String accountSynced(String when) {
    return 'סונכרן: $when';
  }

  @override
  String get accountSyncing => 'בסנכרון…';

  @override
  String get accountSyncOffline =>
      'אין חיבור לרשת. השינויים נשמרים כאן ויסונכרנו בהמשך.';

  @override
  String get accountSyncFailed =>
      'הסנכרון לא הצליח. השינויים נשמרים כאן, והאפליקציה תנסה שוב.';

  @override
  String get accountSyncNow => 'סנכרון כעת';

  @override
  String get accountSessionEnded =>
      'המכשיר נותק מהחשבון. מה שנמצא כאן ממשיך לפעול, אך אינו מסתנכרן.';

  @override
  String get accountWhatSyncs =>
      'מסתנכרנים: יעדים, מה שסומן כגמור, מועדפים, שיעורים אחרונים, המקום בכל שיעור, והעדפות ההאזנה.';

  @override
  String get accountWhatDoesnt =>
      'במכשיר זה בלבד: הורדות, מסך הפתיחה, שפת האפליקציה והמראה.';

  @override
  String get accountPasskeys => 'מפתחות גישה';

  @override
  String accountPasskeyAddedOn(String date) {
    return 'נוסף ב־$date';
  }

  @override
  String get accountPasskeyRemoveQuestion => 'להסיר את מפתח הגישה?';

  @override
  String get accountPasskeyRemoveDetail =>
      'לא תהיה אפשרות להיכנס באמצעותו. ייתכן שהוא עדיין יופיע במכשיר, עד למחיקתו בהגדרות הסיסמאות. עדיין אפשר להיכנס באמצעות האימייל.';

  @override
  String get accountDevices => 'מכשירים מחוברים';

  @override
  String get accountThisDevice => 'מכשיר זה';

  @override
  String accountLastUsed(String when) {
    return 'שימוש אחרון: $when';
  }

  @override
  String accountDeviceSignOutQuestion(String device) {
    return 'לנתק את $device?';
  }

  @override
  String get accountDeviceSignOutDetail =>
      'הסנכרון בו ייפסק. מה שכבר נמצא בו יישאר, עד ליציאה מהחשבון במכשיר עצמו.';

  @override
  String get accountSignOut => 'יציאה מהחשבון';

  @override
  String get accountSigningOut => 'היציאה מתבצעת…';

  @override
  String get accountDeviceSignOut => 'ניתוק';

  @override
  String get accountOnWeb => 'דפדפן';

  @override
  String get accountOnAndroid => 'אנדרואיד';

  @override
  String get accountOnApple => 'אייפון או אייפד';

  @override
  String get accountSignOutQuestion => 'לצאת מהחשבון?';

  @override
  String get accountSignOutDetail =>
      'היעדים ושאר הנתונים השמורים יוסרו מהמכשיר. הם נשארים בחשבון, ויחזרו בכניסה הבאה. ההורדות נשארות כאן.';

  @override
  String get accountSignOutUnsynced =>
      'ייתכן שחלק מהשינויים עדיין לא סונכרנו. הם יישמרו במכשיר בלי להיות מוצגים, ויסונכרנו בכניסה הבאה לחשבון במכשיר זה. ההורדות נשארות כאן.';

  @override
  String get accountDelete => 'מחיקת החשבון';

  @override
  String get accountDeleteDetail =>
      'הפעולה מוחקת את חשבון Torah Learning Tools ואת כל מה שנשמר בו, מהאפליקציות Chassidus Archive, Emunas ו־Shaar HaYichud. אי אפשר לבטל אותה. הסנכרון במכשירים המחוברים ייפסק; מה שכבר נמצא בהם יישאר עד להסרתו שם.';

  @override
  String get accountDeleteKeep =>
      'להשאיר במכשיר את היעדים ושאר הנתונים של אפליקציה זו';

  @override
  String get accountDeleteSendCode => 'שליחת קוד למחיקה באימייל';

  @override
  String get accountDeleteFinal => 'למחוק את החשבון לצמיתות?';

  @override
  String get accountDeleted => 'החשבון נמחק';

  @override
  String get accountPasskeysDetail =>
      'לכניסה בלי קוד: באפליקציות שלנו ובאתר accounts.torahlearningtools.com.';

  @override
  String get accountUsePasskey =>
      'כניסה בטביעת אצבע, בזיהוי פנים או בנעילת המסך';

  @override
  String get accountPasskeyAdd => 'כניסה בלי קוד';

  @override
  String get accountPasskeyExplain =>
      'בפעם הבאה אפשר יהיה להיכנס בביטול נעילת המכשיר, בלי אימייל. זה נקרא מפתח גישה. טביעת האצבע והפנים נשארות במכשיר ואינן מגיעות אלינו.';

  @override
  String get accountPasskeyShared =>
      'כל מי שיכול לפתוח את נעילת המכשיר יוכל להיכנס לחשבון. כדאי להוסיף רק במכשיר אישי.';

  @override
  String get accountPasskeyAdded => 'מפתח הגישה נוסף';

  @override
  String get accountPasskeyNone =>
      'לא נמצא כאן מפתח גישה לחשבון. אפשר להיכנס באמצעות האימייל.';

  @override
  String get accountPasskeyExists => 'כבר יש במכשיר זה מפתח גישה לחשבון.';

  @override
  String get accountPasskeyFailed =>
      'מפתח הגישה לא פעל. עדיין אפשר להיכנס באמצעות האימייל.';

  @override
  String get sleepTimer => 'טיימר שינה';

  @override
  String get sleepTimerDetail => 'הניגון ייעצר מעצמו';

  @override
  String get sleepAtClassEnd => 'בסיום השיעור';

  @override
  String sleepAfterMinutes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString דקות',
      two: 'שתי דקות',
      one: 'דקה אחת',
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
      other: 'הוספת $countString דקות',
      two: 'הוספת שתי דקות',
      one: 'הוספת דקה',
    );
    return '$_temp0';
  }

  @override
  String get sleepTimerOff => 'כיבוי הטיימר';

  @override
  String sleepTimerLeft(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'טיימר שינה: נותרו $countString דקות',
      two: 'טיימר שינה: נותרו שתי דקות',
      one: 'טיימר שינה: נותרה דקה אחת',
    );
    return '$_temp0';
  }

  @override
  String get sleepTimerAtClassEnd => 'טיימר שינה: בסיום השיעור';

  @override
  String get search => 'חיפוש';

  @override
  String get clear => 'ניקוי';

  @override
  String get searchBox => 'חיפוש או שאלה';

  @override
  String get searchIntro => 'חיפוש בתוך השיעורים';

  @override
  String get searchHint =>
      'כתבו מגיד שיעור, ספר, כותרת, או שאלה במילים שלכם, בעברית, ביידיש או באנגלית. לחיצה על תוצאה משמיעה את המקום בשיעור.';

  @override
  String get searchTry => 'אפשר לשאול';

  @override
  String get searchExampleJoy => 'איך שמחים כשקשה?';

  @override
  String get searchExampleWorld => 'למה ברא ה׳ את העולם?';

  @override
  String get searchExampleDavening => 'על מה להתבונן לפני התפילה?';

  @override
  String get searchAnswerIntro =>
      'אפשר גם לקבל תשובה שנכתבת בידי AI מתוך השיעורים. שאלו שאלה ולחצו על ״תשובה של AI״.';

  @override
  String get searchAnswerIntroSignIn =>
      'אחרי הכניסה לחשבון אפשר גם לקבל תשובה שנכתבת בידי AI מתוך השיעורים.';

  @override
  String searchCovered(int count, int all, int percent) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat allNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String allString = allNumberFormat.format(all);

    return 'החיפוש הוא בתוך $countString מתוך $allString שיעורים עד כה ($percent%), ובשאר לפי הכותרת.';
  }

  @override
  String get searchCoverGrows =>
      'צריך להכין כל שיעור לפני שאפשר לחפש בתוכו. בכל שבוע מתווספים עוד, וייקח כמה חודשים עד שכולם יהיו כאן.';

  @override
  String get searchByTitle => 'לפי הכותרת';

  @override
  String searchedFor(String text) {
    return 'החיפוש היה על: $text';
  }

  @override
  String get searchInside => 'בתוך השיעורים';

  @override
  String get searchByAi =>
      'הקרובים בתוכנם תחילה. נמצא בידי AI, מתוך סיכומים שנכתבו בידי AI, וצפויות טעויות. המקור הוא השיעור עצמו.';

  @override
  String get searchNoConnection => 'לחיפוש בתוך השיעורים נדרש חיבור לאינטרנט.';

  @override
  String get searchNothingInside => 'אין דבר קרוב לזה בתוך השיעורים.';

  @override
  String searchAllClasses(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'כל $countString השיעורים';
  }

  @override
  String searchAllMoments(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'כל $countString המקומות';
  }

  @override
  String get answerAsk => 'תשובה של AI';

  @override
  String get answerSignIn => 'התחברות לקבלת תשובה של AI';

  @override
  String get answerBusy => 'קורא בשיעורים…';

  @override
  String get answerNote =>
      'נכתב בידי AI לפי סיכומי ה־AI של שיעורים אלה. צפויות טעויות: לחיצה על מספר משמיעה את השיעור עצמו. בשאלה למעשה יש לשאול רב.';

  @override
  String get answerSent =>
      'השאלה נשלחת ל־Claude, ה־AI של Anthropic, בלי שום פרט מזהה.';

  @override
  String answerOff(String address) {
    return 'משהו לא נכון, או שלא אמור להיות כאן? אפשר לדווח ונבדוק, או לכתוב אל $address.';
  }

  @override
  String get answerReport => 'דיווח על התשובה';

  @override
  String get answerReported =>
      'הדיווח נשלח. תודה. התשובה הזאת לא תינתן לאחרים. העותק שלכם יישאר עד למחיקתו או עד תום 30 הימים.';

  @override
  String get answerAgain => 'לשאול שוב';

  @override
  String get answerSaved =>
      'השאלה והתשובה נשמרות עבורכם 30 יום. אפשר למחוק אותן בכל עת.';

  @override
  String answerFrom(String date, String until) {
    return 'התשובה השמורה שלכם מ־$date. תישמר עד $until.';
  }

  @override
  String get historyTitle => 'השאלות האחרונות שלכם';

  @override
  String get historyKept => 'כל תשובה נשמרת 30 יום מיום השאלה.';

  @override
  String historyAll(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'כל $countString השאלות';
  }

  @override
  String historyDelete(String question) {
    return 'מחיקת השאלה: $question';
  }

  @override
  String get historyDeleteQuestion => 'למחוק את השאלה ואת התשובה?';

  @override
  String get historyDeleteAllQuestion => 'למחוק את כל השאלות והתשובות שלכם?';

  @override
  String get historyDeleteDetail => 'הן יימחקו מהאתר ומהאפליקציה.';

  @override
  String get historyDeleted => 'נמחק.';

  @override
  String get historyDeleteFailed =>
      'המחיקה לא הצליחה. אפשר לנסות שוב בעוד רגע.';

  @override
  String answerFromPublic(String date) {
    return 'התשובה השמורה שלכם מ־$date. תישמר כל עוד היא ציבורית.';
  }

  @override
  String get answerPublicTag => 'ציבורי';

  @override
  String get answerReportedLink => 'הקישור הציבורי שלה אינו פועל עוד.';

  @override
  String get historyPublicKept => 'תשובות ציבוריות נשארות עד להסרתן.';

  @override
  String get historyDeleteLinks => 'גם הקישורים הציבוריים אליהן יפסיקו לפעול.';

  @override
  String get share => 'שיתוף';

  @override
  String get linkCopied => 'הועתק, עם הקישור.';

  @override
  String get openOnWebsite => 'פתיחה באתר';

  @override
  String get classNotHere =>
      'השיעור הזה אינו באפליקציה. ייתכן שנוסף לאתר אחרי העדכון האחרון שלה.';

  @override
  String get shareAnswer => 'שיתוף התשובה';

  @override
  String historyShare(String question) {
    return 'שיתוף התשובה על: $question';
  }

  @override
  String get sharePublic => 'ציבורי: כל מי שיש לו הקישור יכול לראות.';

  @override
  String get shareQuestion => 'לפרסם את התשובה?';

  @override
  String get shareDetail =>
      'כל מי שיש לו הקישור יראה את השאלה, את התשובה ואת השיעורים שלה, בלי שמכם. היא תישאר עד להסרתה.';

  @override
  String get sharePrivate => 'אם יש בשאלה משהו פרטי, עדיף לא לשתף אותה.';

  @override
  String get shareCreate => 'יצירת קישור';

  @override
  String get shareFailed => 'הקישור לא נוצר. אפשר לנסות שוב בעוד רגע.';

  @override
  String get shareReady => 'הקישור מוכן';

  @override
  String get shareCopy => 'העתקת הקישור';

  @override
  String get shareCopied => 'הועתק.';

  @override
  String get shareTakeDown => 'הסרה';

  @override
  String get shareTakeDownQuestion => 'להסיר את התשובה?';

  @override
  String get shareTakeDownDetail =>
      'הקישור יפסיק לפעול אצל כל מי שקיבל אותו. העותק שלכם יישאר עד 30 יום מיום השאלה.';

  @override
  String get shareTakeDownFailed => 'ההסרה לא הצליחה. אפשר לנסות שוב בעוד רגע.';

  @override
  String get answerReportFailed => 'הדיווח לא נשלח. אפשר לנסות שוב בעוד רגע.';

  @override
  String get answerNone => 'אין בשיעורים דבר קרוב דיו כדי לענות על כך.';

  @override
  String get answerShort => 'כדאי לשאול בעוד כמה מילים.';

  @override
  String get answerFailed => 'לא התקבלה תשובה. אפשר לנסות שוב בעוד רגע.';

  @override
  String get answerDayUsedUp =>
      'תשובות ה־AI של היום נוצלו. כל תשובה עולה לנו כסף, ולכן יש תקציב יומי קטן לכולם יחד.';

  @override
  String get answerMonthUsedUp =>
      'תשובות ה־AI של החודש נוצלו. כל תשובה עולה לנו כסף, ולכן יש תקציב חודשי קטן לכולם יחד.';

  @override
  String get answerYourDayUsedUp => 'ניצלתם את כל תשובות ה־AI שלכם להיום.';

  @override
  String get answerYourMonthUsedUp => 'ניצלתם את כל תשובות ה־AI שלכם לחודש זה.';

  @override
  String answerBack(String when) {
    return 'תשובות נוספות יהיו החל מ־$when. בינתיים החיפוש פועל כרגיל.';
  }

  @override
  String get answerOwnAi =>
      'אפשר גם לשאול ב־AI שלכם, כמו Claude או ChatGPT, והוא יחפש בשבילכם בתוך השיעורים.';

  @override
  String answerOwnAiHow(String address) {
    return 'איך מחברים: $address';
  }

  @override
  String answerLeft(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'נותרו $countString היום',
      one: 'נותרה אחת היום',
    );
    return '$_temp0';
  }

  @override
  String answerSource(int number, String time) {
    return 'מקור $number, השמעה מ־$time';
  }

  @override
  String get dataOnce =>
      'נדרש חיבור חד־פעמי לאינטרנט כדי להוריד את הטקסטים ואת רשימת השיעורים. אחר כך האינטרנט נחוץ רק לשיעורים שלא הורדו למכשיר.';

  @override
  String get dataDownloading => 'הורדת הטקסטים ורשימת השיעורים…';

  @override
  String get dataOffline =>
      'אין חיבור לאינטרנט. ההורדה תתחיל מעצמה כשיהיה חיבור.';

  @override
  String get dataServer =>
      'ההורדה אינה פועלת כרגע. ייעשה ניסיון נוסף באופן אוטומטי.';

  @override
  String get dataNoRoom => 'אין די מקום פנוי במכשיר. ההורדה תימשך כשיהיה מקום.';

  @override
  String get dataOldApp =>
      'גרסה זו של האפליקציה ישנה מכדי לקבל את הטקסטים. יש לעדכן את האפליקציה.';

  @override
  String get dataTryNow => 'ניסיון נוסף עכשיו';

  @override
  String get dataKept => 'כל מה שנשמר עדיין כאן.';

  @override
  String dataRest(String percent) {
    return 'הורדת שאר הטקסטים והסיכומים: $percent';
  }

  @override
  String get dataRestOffline =>
      'שאר הטקסטים והסיכומים יורדו כשיהיה חיבור לאינטרנט.';

  @override
  String get dataRestStopped => 'שאר הטקסטים והסיכומים יורדו מאוחר יותר.';

  @override
  String get playlistMake => 'יצירת רשימת השמעה';

  @override
  String get playlistMakeHow =>
      'ה־AI בוחר קטעים מהשיעורים בנושא, להשמעה בזה אחר זה. מה שהוקלד נשלח ל־Claude, ה־AI של Anthropic, בלי שום פרט מזהה.';

  @override
  String get playlistSignIn => 'התחברות ליצירת רשימת השמעה';

  @override
  String playlistIn(String languages) {
    return 'רשימה ב$languages';
  }

  @override
  String twoLanguages(String first, String second) {
    return '$first ו$second';
  }

  @override
  String get playlistOpen => 'הרשימות שלכם בנושא';

  @override
  String playlistNone(String languages) {
    return 'לא נמצא בנושא עד כה דבר ב$languages. בכל שבוע אפשר לחפש בתוך עוד שיעורים, וייתכן שיהיה בהמשך.';
  }

  @override
  String playlistUsedUp(String languages) {
    return 'קיבלתם את כל מה שנמצא בנושא עד כה ב$languages';
  }

  @override
  String get playlistUsedUpWhy =>
      'בכל שבוע אפשר לחפש בתוך עוד שיעורים, וייתכן שיהיה עוד בהמשך.';

  @override
  String playlistAddLanguage(String language) {
    return 'הוספת שיעורים ב$language';
  }

  @override
  String get playlistFirstAgain => 'השמעת הרשימה הראשונה שוב';

  @override
  String get playlistAnother => 'עוד רשימה בנושא';

  @override
  String playlistGoOn(int number) {
    return 'המשך, קטע $number';
  }

  @override
  String playlistParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count קטעים',
      one: 'קטע אחד',
    );
    return '$_temp0';
  }

  @override
  String get playlistNote =>
      'ה־AI בחר את הקטעים וכתב את כותרותיהם מתוך סיכומיו. ייתכנו טעויות: המקור הוא השיעור עצמו.';

  @override
  String playlistMoreFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'נמצא עד כה עוד כדי $count רשימות בערך.',
      one: 'נמצא עד כה עוד כדי רשימה אחת בערך.',
      zero: 'לא נמצא בנושא עוד עד כה.',
    );
    return '$_temp0';
  }

  @override
  String get playlistOthers => 'הרשימות שלכם בנושא זה';

  @override
  String playlistNumber(int number) {
    return 'רשימה $number';
  }

  @override
  String get playlistHeard => 'הושמעה';

  @override
  String get playlistPartHeard => 'הושמע';

  @override
  String playlistPartOf(int number, int count) {
    return 'קטע $number מתוך $count';
  }

  @override
  String get playlistOpenClass => 'פתיחת השיעור המלא';

  @override
  String get playlistKeepListening => 'להמשיך בשיעור הזה';

  @override
  String playlistBack(String topic, int number) {
    return 'חזרה אל $topic, קטע $number';
  }

  @override
  String get playlistNextPart => 'הקטע הבא';

  @override
  String get playlistPreviousPart => 'הקטע הקודם';

  @override
  String get playlistsTitle => 'רשימות ההשמעה שלכם';

  @override
  String playlistsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count רשימות',
      one: 'רשימה אחת',
    );
    return '$_temp0';
  }

  @override
  String get playlistsFailed => 'הרשימות לא נטענו.';

  @override
  String get playlistTopicParsha => 'פרשת השבוע';

  @override
  String get playlistTopicJoy => 'שמחה';

  @override
  String get playlistTopicDavening => 'תפילה';

  @override
  String get playlistTopicTrust => 'ביטחון בה׳';

  @override
  String get playlistTopicHumility => 'ענווה';

  @override
  String get playlistDelete => 'מחיקת הרשימה הזאת';

  @override
  String get playlistDeleteTopic => 'מחיקת כל הרשימות בנושא';

  @override
  String get playlistDeleteQuestion => 'למחוק את הרשימה הזאת?';

  @override
  String get playlistDeleteTopicQuestion =>
      'למחוק את כל הרשימות שלכם בנושא זה?';

  @override
  String get playlistDeleteDetail =>
      'המחיקה היא מהחשבון שלכם בכל המכשירים, וקישור ציבורי, אם יש, יפסיק לפעול.';

  @override
  String get playlistExport => 'ייצוא לקובץ';

  @override
  String get playlistShare => 'שיתוף הרשימה';

  @override
  String get playlistShareQuestion => 'לפרסם את הרשימה?';

  @override
  String get playlistShareDetail =>
      'כל מי שיש לו הקישור יראה את הנושא ואת הקטעים ויוכל להשמיע אותם, בלי שמכם. היא תישאר עד להסרתה.';

  @override
  String get playlistSharePrivate => 'אם יש בנושא משהו פרטי, עדיף לא לשתף.';

  @override
  String get playlistPublic => 'ציבורית: כל מי שיש לו הקישור יכול להשמיע אותה.';

  @override
  String get playlistTakeDownQuestion => 'להסיר את הרשימה?';

  @override
  String get playlistTakeDownDetail =>
      'הקישור יפסיק לפעול אצל כל מי שקיבל אותו. הרשימה תישאר שלכם.';

  @override
  String get playlistReport => 'דיווח על הרשימה';

  @override
  String get playlistReported => 'הדיווח נשלח. תודה. נבדוק את הדבר.';

  @override
  String get playlistRefused =>
      'אי אפשר ליצור רשימה על כך. נסו נושא, כגון שמחה או ביטחון בה׳.';

  @override
  String get playlistHelp =>
      'אם אתם בסכנה, אם פוגעים בכם או אם יש לכם מחשבות על סיום החיים, פנו עכשיו לעזרה: לשירותי החירום ולאדם שאתם סומכים עליו. במחשבות אובדניות אפשר להתקשר לער״ן, 1201, בישראל, או ל־988 בארצות הברית ובקנדה. אינכם צריכים להיות עם זה לבד.';

  @override
  String get playlistFailed => 'הרשימה לא נוצרה. אפשר לנסות שוב בעוד רגע.';

  @override
  String playlistBudgetUsedUp(String when) {
    return 'התקציב הקטן שלנו ל־AI נוצל לעת עתה. נושאים חדשים יהיו אפשריים שוב החל מ־$when. הרשימות שיש לכם ממשיכות לפעול.';
  }

  @override
  String playlistYoursUsedUp(String when) {
    return 'ניצלתם את הנושאים החדשים שלכם לעת עתה. יהיו עוד החל מ־$when.';
  }

  @override
  String get playlistsTab => 'רשימות';

  @override
  String get playlistWithAi => 'רשימה בעזרת AI';

  @override
  String get playlistWithAiHow =>
      'בוחרים נושא, וה־AI בוחר קטעים מהשיעורים בנושא.';

  @override
  String get playlistNeedsAccount => 'לשם כך צריך להתחבר.';

  @override
  String get playlistOwn => 'רשימה משלכם';

  @override
  String get playlistOwnHow => 'בוחרים את השיעורים בעצמכם.';

  @override
  String get playlistsWithAi => 'נוצרו בעזרת AI';

  @override
  String playlistsAllOf(int count) {
    return 'הצגת כל $count';
  }

  @override
  String get playlistsOnDevice => 'נשמרות במכשיר הזה.';

  @override
  String get playlistAiTitle => 'יצירת רשימה בעזרת AI';

  @override
  String get playlistAbout => 'על מה תרצו לשמוע?';

  @override
  String get playlistWaiting =>
      'בוחר קטעים. זה יכול לקחת כדקה, ואפשר לצאת בינתיים מהעמוד.';

  @override
  String playlistBusyOn(String topic) {
    return 'בוחר קטעים בנושא $topic…';
  }

  @override
  String playlistReady(String topic) {
    return 'הרשימה בנושא $topic מוכנה';
  }

  @override
  String get playlistAnotherHow => 'קטעים אחרים באותו נושא. הרשימה הזאת נשארת.';

  @override
  String get playlistSave => 'שמירה ברשימות שלכם';

  @override
  String get playlistSaved => 'נשמרה ברשימות שלכם';

  @override
  String get playlistIsSaved => 'נמצאת ברשימות שלכם';

  @override
  String get playlistFromSearch => 'להפוך את זה לרשימת השמעה';

  @override
  String get playlistAddTo => 'הוספה לרשימה';

  @override
  String get playlistNew => 'רשימה חדשה';

  @override
  String get playlistCreate => 'יצירה';

  @override
  String playlistAdded(String name) {
    return 'נוסף לרשימה $name';
  }

  @override
  String playlistAlready(String name) {
    return 'כבר נמצא ברשימה $name';
  }

  @override
  String playlistTooMany(int count) {
    return 'יש כאן $count שיעורים, יותר מדי להוספה בבת אחת. כדאי לבחור חלק קטן יותר.';
  }

  @override
  String get playlistNothingToAdd => 'אין כאן שיעורים להוספה.';

  @override
  String get playlistAddClasses => 'הוספת שיעורים';

  @override
  String get playlistOwnEmpty =>
      'אין כאן עדיין שיעורים. פתחו שיעור, או כל דף של שיעורים, ולחצו על ״הוספה לרשימה״.';

  @override
  String playlistGoOnAt(int number, int count) {
    return 'המשך, $number מתוך $count';
  }

  @override
  String playlistPlace(int number, int count) {
    return '$number מתוך $count';
  }

  @override
  String get playlistEdit => 'עריכה';

  @override
  String get playlistEditDone => 'סיום';

  @override
  String get playlistMove => 'הזזה';

  @override
  String get playlistRemoved => 'הוסר';

  @override
  String get playlistOwnDeleteDetail => 'השיעורים עצמם נשארים בספרייה.';

  @override
  String get playlistGone => 'הרשימה הזאת נמחקה';

  @override
  String get playlistNotHere => 'השיעור הזה אינו באפליקציה.';

  @override
  String get playlistWaitingHere => 'בוחר קטעים. זה יכול לקחת כדקה.';

  @override
  String get playlistFromSearchHow =>
      'ה־AI בוחר קטעים מהשיעורים בנושא, להשמעה בזה אחר זה. מה שהוקלד נשלח ל־Claude, ה־AI של Anthropic.';

  @override
  String get goalWithAi => 'יצירת יעד בעזרת AI';

  @override
  String get goalAiHow => 'שיעורים שלמים, לפי סדר הלימוד.';

  @override
  String get goalAiAbout => 'על מה תרצו ללמוד?';

  @override
  String get goalAiLevel => 'אילו שיעורים?';

  @override
  String get goalAiBeginning => 'מוסבר מההתחלה';

  @override
  String get goalAiSome => 'למי שלמד קצת חסידות';

  @override
  String get goalAiDepth => 'בעיון';

  @override
  String get goalAiIn => 'שפות השיעורים';

  @override
  String get goalAiFind => 'חיפוש שיעורים';

  @override
  String get goalAiSignIn => 'התחברות לחיפוש שיעורים';

  @override
  String get goalAiSent =>
      'ה־AI בוחר את השיעורים. מה שהוקלד נשלח ל־Claude, ה־AI של Anthropic, בלי שום פרט מזהה.';

  @override
  String get goalAiWaiting =>
      'מחפש שיעורים. זה יכול לקחת כדקה, ואפשר לצאת בינתיים מהעמוד.';

  @override
  String goalAiReady(String topic) {
    return 'השיעורים בנושא $topic מוכנים לבחירה';
  }

  @override
  String get goalAiNote =>
      'ה־AI בחר את השיעורים וכתב את השורות עליהם, והוא עלול לטעות. אפשר להסיר את הסימון ממה שלא מתאים.';

  @override
  String get goalAiChose => 'השיעורים נבחרו על ידי AI.';

  @override
  String goalAiFew(int count, String languages) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'נמצאו בנושא רק $count שיעורים ב$languages.',
      two: 'נמצאו בנושא רק שני שיעורים ב$languages.',
      one: 'נמצא בנושא רק שיעור אחד ב$languages.',
    );
    return '$_temp0 עדיין אי אפשר לחפש בתוך כל השיעורים.';
  }

  @override
  String goalAiNone(String languages) {
    return 'לא נמצאו בנושא שיעורים ב$languages. עדיין אי אפשר לחפש בתוך כל השיעורים.';
  }

  @override
  String goalAiAlso(String language) {
    return 'לחפש גם ב$language';
  }

  @override
  String get goalAiHarder => 'לחפש שיעורים קשים יותר';

  @override
  String get goalAiEasier => 'לחפש שיעורים קלים יותר';

  @override
  String get goalAiChange => 'שינוי הבקשה';

  @override
  String get goalAiReport => 'דיווח על השיעורים האלה';

  @override
  String get goalAiRefused =>
      'אי אפשר ליצור יעד על כך. נסו נושא, כגון שמחה או ביטחון בה׳.';

  @override
  String get goalAiFailed => 'לא נבחרו שיעורים. אפשר לנסות שוב בעוד רגע.';

  @override
  String goalAiBudgetUsedUp(String when) {
    return 'התקציב הקטן שלנו ל־AI נוצל לעת עתה. אפשר לנסות שוב החל מ־$when. אפשר גם לקבוע יעד מכל עמוד של שיעורים.';
  }

  @override
  String goalAiYoursUsedUp(String when) {
    return 'ניצלתם את יעדי ה־AI שלכם לעת עתה. יהיו עוד החל מ־$when. אפשר גם לקבוע יעד מכל עמוד של שיעורים.';
  }

  @override
  String goalItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count פריטים',
      two: 'שני פריטים',
      one: 'פריט אחד',
    );
    return '$_temp0';
  }

  @override
  String goalItemsDone(int done, int total) {
    return 'הושלמו $done מתוך $total';
  }
}
