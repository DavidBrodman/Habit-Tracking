import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_uk.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
    Locale('uk'),
  ];

  /// Application name
  ///
  /// In en, this message translates to:
  /// **'HabitSpark'**
  String get appTitle;

  /// Bottom navigation label for Today tab
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// Bottom navigation label for Progress tab
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get navProgress;

  /// Bottom navigation label for Avatar tab
  ///
  /// In en, this message translates to:
  /// **'Avatar'**
  String get navAvatar;

  /// Bottom navigation label for Settings tab
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// App bar title on the Today screen
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayTitle;

  /// Placeholder heading on the Today screen
  ///
  /// In en, this message translates to:
  /// **'Your daily habits will appear here'**
  String get todayPlaceholderTitle;

  /// Placeholder subtitle on the Today screen
  ///
  /// In en, this message translates to:
  /// **'Track full completions or use the 2-minute rule to keep your streak alive and earn tokens.'**
  String get todayPlaceholderSubtitle;

  /// Label above the daily progress bar
  ///
  /// In en, this message translates to:
  /// **'Daily progress'**
  String get todayProgressLabel;

  /// Shows how many habits are completed today
  ///
  /// In en, this message translates to:
  /// **'{completed} of {total} done'**
  String todayProgressCount(int completed, int total);

  /// Celebration label when all scheduled habits are done
  ///
  /// In en, this message translates to:
  /// **'All habits completed for today!'**
  String get todayAllCompleted;

  /// Empty state heading when no habits exist
  ///
  /// In en, this message translates to:
  /// **'No habits yet'**
  String get todayEmptyTitle;

  /// Empty state subtitle when no habits exist
  ///
  /// In en, this message translates to:
  /// **'Tap + to create your first habit and start earning tokens.'**
  String get todayEmptySubtitle;

  /// Empty state heading when habits exist but none are scheduled today
  ///
  /// In en, this message translates to:
  /// **'Nothing scheduled for today'**
  String get todayRestDayTitle;

  /// Empty state subtitle when no habits are scheduled today
  ///
  /// In en, this message translates to:
  /// **'Enjoy your rest day or tap + to add a habit for today.'**
  String get todayRestDaySubtitle;

  /// Tooltip for floating action button to add a habit
  ///
  /// In en, this message translates to:
  /// **'Add habit'**
  String get todayAddHabitTooltip;

  /// Tooltip for edit button on a habit card
  ///
  /// In en, this message translates to:
  /// **'Edit habit'**
  String get todayEditHabitTooltip;

  /// Current user token balance with pluralization
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} token} other{{count} tokens}}'**
  String todayTokensLabel(int count);

  /// Positive token delta popup text
  ///
  /// In en, this message translates to:
  /// **'+{amount}'**
  String todayTokenDeltaPositive(int amount);

  /// Negative token delta popup text
  ///
  /// In en, this message translates to:
  /// **'-{amount}'**
  String todayTokenDeltaNegative(int amount);

  /// Mini button label for 2-minute rule completion
  ///
  /// In en, this message translates to:
  /// **'2 min'**
  String get todayTwoMinuteButton;

  /// Tooltip for 2-minute completion mini button
  ///
  /// In en, this message translates to:
  /// **'Complete with 2-minute rule (+5)'**
  String get todayTwoMinuteTooltip;

  /// Tooltip for full completion toggle
  ///
  /// In en, this message translates to:
  /// **'Mark full completion (+10)'**
  String get todayFullCompleteTooltip;

  /// Badge text shown when habit is completed via 2-minute rule
  ///
  /// In en, this message translates to:
  /// **'2-min rule'**
  String get todayTwoMinuteCompletedBadge;

  /// Badge text shown when habit is fully completed
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get todayCompletedBadge;

  /// Habit stacking cue displayed on habit card
  ///
  /// In en, this message translates to:
  /// **'After {anchor}'**
  String todayHabitStackDisplay(String anchor);

  /// 2-minute rule description displayed on habit card
  ///
  /// In en, this message translates to:
  /// **'2 min: {rule}'**
  String todayTwoMinuteHint(String rule);

  /// Short hint explaining full vs 2-minute completion gestures
  ///
  /// In en, this message translates to:
  /// **'Tap to complete (+10) • Hold or tap 2 min (+5)'**
  String get todayGestureHint;

  /// App bar title when creating a habit
  ///
  /// In en, this message translates to:
  /// **'New habit'**
  String get habitFormCreateTitle;

  /// App bar title when editing a habit
  ///
  /// In en, this message translates to:
  /// **'Edit habit'**
  String get habitFormEditTitle;

  /// Save action label on habit form
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get habitFormSaveButton;

  /// Delete button label on edit habit form
  ///
  /// In en, this message translates to:
  /// **'Delete habit'**
  String get habitFormDeleteButton;

  /// Confirmation dialog title before deleting a habit
  ///
  /// In en, this message translates to:
  /// **'Delete habit?'**
  String get habitFormDeleteDialogTitle;

  /// Confirmation dialog body before deleting a habit
  ///
  /// In en, this message translates to:
  /// **'This habit will be removed from your schedule. Your earned tokens will stay.'**
  String get habitFormDeleteDialogBody;

  /// Cancel button label in confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get habitFormCancelButton;

  /// Confirm delete button label in confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get habitFormConfirmDeleteButton;

  /// Text field label for habit title
  ///
  /// In en, this message translates to:
  /// **'Habit name'**
  String get habitFormNameLabel;

  /// Hint text for habit title
  ///
  /// In en, this message translates to:
  /// **'e.g. Read a book'**
  String get habitFormNameHint;

  /// Validation error when habit name is empty
  ///
  /// In en, this message translates to:
  /// **'Please enter a habit name'**
  String get habitFormNameRequired;

  /// Text field label for 2-minute rule
  ///
  /// In en, this message translates to:
  /// **'2-minute rule (optional)'**
  String get habitFormTwoMinuteLabel;

  /// Hint text for 2-minute rule
  ///
  /// In en, this message translates to:
  /// **'e.g. Read 1 page'**
  String get habitFormTwoMinuteHint;

  /// Helper text for 2-minute rule
  ///
  /// In en, this message translates to:
  /// **'Minimal version for busy days (+5 tokens)'**
  String get habitFormTwoMinuteHelper;

  /// Text field label for habit stacking cue
  ///
  /// In en, this message translates to:
  /// **'Habit stacking (optional)'**
  String get habitFormStackLabel;

  /// Hint text for habit stacking cue
  ///
  /// In en, this message translates to:
  /// **'e.g. Morning coffee'**
  String get habitFormStackHint;

  /// Helper text for habit stacking cue
  ///
  /// In en, this message translates to:
  /// **'Existing habit that triggers this one'**
  String get habitFormStackHelper;

  /// Live formula preview for habit stacking
  ///
  /// In en, this message translates to:
  /// **'After {anchor}, I will {habit}'**
  String habitFormStackPreview(String anchor, String habit);

  /// Section label for weekday schedule picker
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get habitFormScheduleLabel;

  /// Validation error when no weekdays are selected
  ///
  /// In en, this message translates to:
  /// **'Select at least one day'**
  String get habitFormScheduleError;

  /// Action chip to select all 7 days
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get habitFormEverydayLabel;

  /// Section label for habit color picker
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get habitFormColorLabel;

  /// Section label for habit icon picker
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get habitFormIconLabel;

  /// Short label for Monday
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get weekdayShortMon;

  /// Short label for Tuesday
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get weekdayShortTue;

  /// Short label for Wednesday
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get weekdayShortWed;

  /// Short label for Thursday
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get weekdayShortThu;

  /// Short label for Friday
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get weekdayShortFri;

  /// Short label for Saturday
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get weekdayShortSat;

  /// Short label for Sunday
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get weekdayShortSun;

  /// App bar title on the Progress screen
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progressTitle;

  /// Placeholder heading on the Progress screen
  ///
  /// In en, this message translates to:
  /// **'Activity heatmap & streaks'**
  String get progressPlaceholderTitle;

  /// Placeholder subtitle on the Progress screen
  ///
  /// In en, this message translates to:
  /// **'Your consistency grid, current streak, and best streak will be tracked here.'**
  String get progressPlaceholderSubtitle;

  /// App bar title on the Avatar screen
  ///
  /// In en, this message translates to:
  /// **'Avatar'**
  String get avatarTitle;

  /// Placeholder heading on the Avatar screen
  ///
  /// In en, this message translates to:
  /// **'Avatar & Shop'**
  String get avatarPlaceholderTitle;

  /// Placeholder subtitle on the Avatar screen
  ///
  /// In en, this message translates to:
  /// **'Spend earned tokens and unlock milestone items to customize your avatar.'**
  String get avatarPlaceholderSubtitle;

  /// App bar title on the Settings screen
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Section header for appearance settings
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearanceSection;

  /// Label for theme mode selector
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsThemeLabel;

  /// Option to follow system theme
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// Option for light theme
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// Option for dark theme
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// Section header for language settings
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageSection;

  /// Label for language selector
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get settingsLanguageLabel;

  /// Option to follow system language
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsLanguageSystem;

  /// Native name for Ukrainian language option
  ///
  /// In en, this message translates to:
  /// **'Українська'**
  String get settingsLanguageUkrainian;

  /// Native name for English language option
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;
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
      <String>['en', 'uk'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'uk':
      return AppLocalizationsUk();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
