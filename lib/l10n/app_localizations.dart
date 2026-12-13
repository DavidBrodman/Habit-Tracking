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

  /// Short hint explaining swipe gestures on habit cards
  ///
  /// In en, this message translates to:
  /// **'Swipe right to edit • Swipe left to delete'**
  String get todayGestureHint;

  /// Swipe right background label to edit habit
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get todaySwipeEditLabel;

  /// Swipe left background label to delete habit
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get todaySwipeDeleteLabel;

  /// Explicit button label for 2-minute rule completion
  ///
  /// In en, this message translates to:
  /// **'2 min (+5)'**
  String get todayTwoMinuteActionButton;

  /// Button label after 2-minute completion is marked
  ///
  /// In en, this message translates to:
  /// **'2 min done'**
  String get todayTwoMinuteDoneLabel;

  /// Explicit button label for full completion
  ///
  /// In en, this message translates to:
  /// **'Full (+10)'**
  String get todayFullActionButton;

  /// Button label to upgrade from 2-minute rule to full completion
  ///
  /// In en, this message translates to:
  /// **'Finish (+5)'**
  String get todayUpgradeFullActionButton;

  /// Status label when a habit is locked as fully completed today
  ///
  /// In en, this message translates to:
  /// **'Completed for today'**
  String get todayCompletedLockedBadge;

  /// SnackBar notification when user earns the 2-day comeback bonus
  ///
  /// In en, this message translates to:
  /// **'2-day comeback streak! Bonus +{bonus} tokens'**
  String todayComebackBonusSnackBar(int bonus);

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

  /// Section header for tutorial replay in settings
  ///
  /// In en, this message translates to:
  /// **'Guide'**
  String get settingsTutorialSection;

  /// Button label to replay the onboarding stories
  ///
  /// In en, this message translates to:
  /// **'Show tutorial again'**
  String get settingsReplayOnboarding;

  /// Subtitle for replay onboarding button
  ///
  /// In en, this message translates to:
  /// **'Review 2-minute rule, tokens, swipes, and bonuses'**
  String get settingsReplayOnboardingSubtitle;

  /// Tooltip for closing onboarding
  ///
  /// In en, this message translates to:
  /// **'Close tutorial'**
  String get onboardingCloseTooltip;

  /// Button to move to the next onboarding slide
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNextButton;

  /// Button to finish onboarding on the last slide
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingDoneButton;

  /// Hint text at the bottom of onboarding stories
  ///
  /// In en, this message translates to:
  /// **'Tap left or right to switch slides'**
  String get onboardingTapHint;

  /// Title of onboarding slide 1
  ///
  /// In en, this message translates to:
  /// **'The 2-Minute Rule'**
  String get onboardingSlide1Title;

  /// Body text of onboarding slide 1
  ///
  /// In en, this message translates to:
  /// **'Low on energy or time? Tap the 2-minute button to do a tiny version of your habit and keep your momentum alive.'**
  String get onboardingSlide1Body;

  /// Highlight badge on onboarding slide 1
  ///
  /// In en, this message translates to:
  /// **'+5 tokens'**
  String get onboardingSlide1Badge;

  /// Title of onboarding slide 2
  ///
  /// In en, this message translates to:
  /// **'Earn Tokens Every Day'**
  String get onboardingSlide2Title;

  /// Body text of onboarding slide 2
  ///
  /// In en, this message translates to:
  /// **'Earn +5 tokens for the 2-minute rule and +10 for full completion. Once fully done, your win is locked in for today!'**
  String get onboardingSlide2Body;

  /// Highlight badge on onboarding slide 2
  ///
  /// In en, this message translates to:
  /// **'+10 tokens'**
  String get onboardingSlide2Badge;

  /// Title of onboarding slide 3
  ///
  /// In en, this message translates to:
  /// **'Quick Card Swipes'**
  String get onboardingSlide3Title;

  /// Body text of onboarding slide 3
  ///
  /// In en, this message translates to:
  /// **'Swipe a habit right to edit its details, or swipe left to remove it with a confirmation dialog.'**
  String get onboardingSlide3Body;

  /// Visual chip explaining right swipe
  ///
  /// In en, this message translates to:
  /// **'Right -> Edit'**
  String get onboardingSlide3EditChip;

  /// Visual chip explaining left swipe
  ///
  /// In en, this message translates to:
  /// **'Left <- Delete'**
  String get onboardingSlide3DeleteChip;

  /// Title of onboarding slide 4
  ///
  /// In en, this message translates to:
  /// **'Comeback Bonus'**
  String get onboardingSlide4Title;

  /// Body text of onboarding slide 4
  ///
  /// In en, this message translates to:
  /// **'Started with 2 minutes and came back later to finish fully? Do this 2 days in a row for an extra +5 bonus tokens!'**
  String get onboardingSlide4Body;

  /// Highlight badge on onboarding slide 4
  ///
  /// In en, this message translates to:
  /// **'+5 bonus'**
  String get onboardingSlide4Badge;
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
