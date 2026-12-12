import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('ar'), Locale('en'), Locale('fr')];

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Showing saved results.'**
  String get offlineBanner;

  /// No description provided for @opportunitiesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 opportunity} other{{count} opportunities}}'**
  String opportunitiesCount(int count);

  /// No description provided for @exploreWhatsNext.
  ///
  /// In en, this message translates to:
  /// **'EXPLORE WHAT\'S NEXT'**
  String get exploreWhatsNext;

  /// No description provided for @findYourNextOpportunity.
  ///
  /// In en, this message translates to:
  /// **'Find Your Next\nOpportunity'**
  String get findYourNextOpportunity;

  /// No description provided for @discoverOpportunities.
  ///
  /// In en, this message translates to:
  /// **'Discover opportunities that match your skills.'**
  String get discoverOpportunities;

  /// No description provided for @recommendedForYou.
  ///
  /// In en, this message translates to:
  /// **'Recommended for You'**
  String get recommendedForYou;

  /// No description provided for @noOpportunitiesYet.
  ///
  /// In en, this message translates to:
  /// **'No opportunities yet'**
  String get noOpportunitiesYet;

  /// No description provided for @noOpportunitiesMessage.
  ///
  /// In en, this message translates to:
  /// **'Check back soon. New posts appear here.'**
  String get noOpportunitiesMessage;

  /// No description provided for @applicants.
  ///
  /// In en, this message translates to:
  /// **'Applicants'**
  String get applicants;

  /// No description provided for @noApplicantsYet.
  ///
  /// In en, this message translates to:
  /// **'No applicants yet'**
  String get noApplicantsYet;

  /// No description provided for @noApplicantsMessage.
  ///
  /// In en, this message translates to:
  /// **'New applications will appear here.'**
  String get noApplicantsMessage;

  /// No description provided for @viewCv.
  ///
  /// In en, this message translates to:
  /// **'View CV'**
  String get viewCv;

  /// No description provided for @viewCvNamed.
  ///
  /// In en, this message translates to:
  /// **'View CV · {fileName}'**
  String viewCvNamed(String fileName);

  /// No description provided for @couldNotOpenCv.
  ///
  /// In en, this message translates to:
  /// **'Could not open the CV.'**
  String get couldNotOpenCv;

  /// No description provided for @skillsLabel.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get skillsLabel;

  /// No description provided for @coverMessageTitle.
  ///
  /// In en, this message translates to:
  /// **'Cover message'**
  String get coverMessageTitle;

  /// No description provided for @noCoverMessage.
  ///
  /// In en, this message translates to:
  /// **'No cover message.'**
  String get noCoverMessage;

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusLabel;

  /// No description provided for @applicantStatusChanged.
  ///
  /// In en, this message translates to:
  /// **'{name}: {status}'**
  String applicantStatusChanged(String name, String status);

  /// No description provided for @openProfile.
  ///
  /// In en, this message translates to:
  /// **'Open profile'**
  String get openProfile;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get viewDetails;

  /// No description provided for @searchOpportunitiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Search Opportunities'**
  String get searchOpportunitiesTitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Job title, skill or keyword'**
  String get searchHint;

  /// No description provided for @allLocations.
  ///
  /// In en, this message translates to:
  /// **'All locations'**
  String get allLocations;

  /// No description provided for @allTypes.
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get allTypes;

  /// No description provided for @noMatchesFound.
  ///
  /// In en, this message translates to:
  /// **'No matches found'**
  String get noMatchesFound;

  /// No description provided for @noMatchesMessage.
  ///
  /// In en, this message translates to:
  /// **'Try another keyword or remove some filters.'**
  String get noMatchesMessage;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @pageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get pageNotFound;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please log in again.'**
  String get sessionExpired;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// No description provided for @navMyPosts.
  ///
  /// In en, this message translates to:
  /// **'My Posts'**
  String get navMyPosts;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'WELCOME BACK!'**
  String get welcomeBack;

  /// No description provided for @manageYourOpportunities.
  ///
  /// In en, this message translates to:
  /// **'Manage Your\nOpportunities'**
  String get manageYourOpportunities;

  /// No description provided for @addNewOpportunity.
  ///
  /// In en, this message translates to:
  /// **'Add New Opportunity'**
  String get addNewOpportunity;

  /// No description provided for @recentPosts.
  ///
  /// In en, this message translates to:
  /// **'Recent Posts'**
  String get recentPosts;

  /// No description provided for @noPostsYet.
  ///
  /// In en, this message translates to:
  /// **'No posts yet'**
  String get noPostsYet;

  /// No description provided for @noPostsHomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Add New Opportunity\" to publish your first post.'**
  String get noPostsHomeMessage;

  /// No description provided for @noPostsMyPostsMessage.
  ///
  /// In en, this message translates to:
  /// **'Your published opportunities will appear here.'**
  String get noPostsMyPostsMessage;

  /// No description provided for @addNewShort.
  ///
  /// In en, this message translates to:
  /// **'+ Add New'**
  String get addNewShort;

  /// No description provided for @postOptions.
  ///
  /// In en, this message translates to:
  /// **'Post options'**
  String get postOptions;

  /// No description provided for @viewApplicants.
  ///
  /// In en, this message translates to:
  /// **'View applicants'**
  String get viewApplicants;

  /// No description provided for @applicantsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 applicant} other{{count} applicants}}'**
  String applicantsCount(int count);

  /// No description provided for @editPost.
  ///
  /// In en, this message translates to:
  /// **'Edit post'**
  String get editPost;

  /// No description provided for @closePost.
  ///
  /// In en, this message translates to:
  /// **'Close post (stop applications)'**
  String get closePost;

  /// No description provided for @reopenPost.
  ///
  /// In en, this message translates to:
  /// **'Reopen post'**
  String get reopenPost;

  /// No description provided for @deletePost.
  ///
  /// In en, this message translates to:
  /// **'Delete post'**
  String get deletePost;

  /// No description provided for @postUpdated.
  ///
  /// In en, this message translates to:
  /// **'Post updated.'**
  String get postUpdated;

  /// No description provided for @postClosed.
  ///
  /// In en, this message translates to:
  /// **'Post closed.'**
  String get postClosed;

  /// No description provided for @postReopened.
  ///
  /// In en, this message translates to:
  /// **'Post reopened.'**
  String get postReopened;

  /// No description provided for @postDeleted.
  ///
  /// In en, this message translates to:
  /// **'Post deleted.'**
  String get postDeleted;

  /// No description provided for @deletePostTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this post?'**
  String get deletePostTitle;

  /// No description provided for @deletePostMessage.
  ///
  /// In en, this message translates to:
  /// **'This removes \"{title}\" and its {applicants}. This cannot be undone.'**
  String deletePostMessage(String title, String applicants);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Your next opportunity starts\nhere.'**
  String get splashTagline;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @logInToContinue.
  ///
  /// In en, this message translates to:
  /// **'Log in to continue.'**
  String get logInToContinue;

  /// No description provided for @emailAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailAddressLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get logIn;

  /// No description provided for @noAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? '**
  String get noAccountPrompt;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @haveAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get haveAccountPrompt;

  /// No description provided for @joinHiring.
  ///
  /// In en, this message translates to:
  /// **'Join Khadamni and start hiring.'**
  String get joinHiring;

  /// No description provided for @joinToday.
  ///
  /// In en, this message translates to:
  /// **'Join Khadamni today.'**
  String get joinToday;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullNameLabel;

  /// No description provided for @phoneNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumberLabel;

  /// No description provided for @companyNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Company Name'**
  String get companyNameLabel;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPasswordLabel;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @appNameOverline.
  ///
  /// In en, this message translates to:
  /// **'KHADAMNI'**
  String get appNameOverline;

  /// No description provided for @chooseRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Your Account'**
  String get chooseRoleTitle;

  /// No description provided for @chooseRoleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose how you want to use Khadamni.'**
  String get chooseRoleSubtitle;

  /// No description provided for @roleSeekerTitle.
  ///
  /// In en, this message translates to:
  /// **'I\'m Looking for a Job'**
  String get roleSeekerTitle;

  /// No description provided for @roleSeekerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Find jobs and freelance opportunities.'**
  String get roleSeekerSubtitle;

  /// No description provided for @roleEmployerTitle.
  ///
  /// In en, this message translates to:
  /// **'I\'m Hiring'**
  String get roleEmployerTitle;

  /// No description provided for @roleEmployerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Post opportunities and find candidates.'**
  String get roleEmployerSubtitle;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email address is required'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get emailInvalid;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get passwordRequired;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters'**
  String get passwordTooShort;

  /// No description provided for @phoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number'**
  String get phoneInvalid;

  /// No description provided for @fullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Full name is required'**
  String get fullNameRequired;

  /// No description provided for @companyNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Company name is required'**
  String get companyNameRequired;

  /// No description provided for @titleRequired.
  ///
  /// In en, this message translates to:
  /// **'Title is required'**
  String get titleRequired;

  /// No description provided for @locationRequired.
  ///
  /// In en, this message translates to:
  /// **'Location is required'**
  String get locationRequired;

  /// No description provided for @descriptionRequired.
  ///
  /// In en, this message translates to:
  /// **'Description is required'**
  String get descriptionRequired;

  /// No description provided for @requiredSkillsRequired.
  ///
  /// In en, this message translates to:
  /// **'Required skills is required'**
  String get requiredSkillsRequired;

  /// No description provided for @applyTitle.
  ///
  /// In en, this message translates to:
  /// **'Apply for Opportunity'**
  String get applyTitle;

  /// No description provided for @applicantFullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Applicant\'s Full Name'**
  String get applicantFullNameLabel;

  /// No description provided for @applicantEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Applicant\'s Email Address'**
  String get applicantEmailLabel;

  /// No description provided for @cvUploadLabel.
  ///
  /// In en, this message translates to:
  /// **'CV upload'**
  String get cvUploadLabel;

  /// No description provided for @coverMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Optional Cover Message'**
  String get coverMessageLabel;

  /// No description provided for @coverMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Tell the employer why you are a good fit…'**
  String get coverMessageHint;

  /// No description provided for @submitApplication.
  ///
  /// In en, this message translates to:
  /// **'Submit Application'**
  String get submitApplication;

  /// No description provided for @applicationSent.
  ///
  /// In en, this message translates to:
  /// **'Application sent!'**
  String get applicationSent;

  /// No description provided for @applicationSentBody.
  ///
  /// In en, this message translates to:
  /// **'{company} will review your application for {title} and contact you by email.'**
  String applicationSentBody(String company, String title);

  /// No description provided for @applyDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get applyDone;

  /// No description provided for @cvUploadPrompt.
  ///
  /// In en, this message translates to:
  /// **'Upload your CV'**
  String get cvUploadPrompt;

  /// No description provided for @cvUploadHint.
  ///
  /// In en, this message translates to:
  /// **'PDF, DOC or DOCX · max 5 MB'**
  String get cvUploadHint;

  /// No description provided for @cvTapToChange.
  ///
  /// In en, this message translates to:
  /// **'{size} · Tap to change'**
  String cvTapToChange(String size);

  /// No description provided for @removeFile.
  ///
  /// In en, this message translates to:
  /// **'Remove file'**
  String get removeFile;

  /// No description provided for @cvMissing.
  ///
  /// In en, this message translates to:
  /// **'Please upload your CV.'**
  String get cvMissing;

  /// No description provided for @cvInvalidType.
  ///
  /// In en, this message translates to:
  /// **'Please choose a PDF, DOC or DOCX file.'**
  String get cvInvalidType;

  /// No description provided for @cvTooLarge.
  ///
  /// In en, this message translates to:
  /// **'File is too large (max 5 MB).'**
  String get cvTooLarge;

  /// No description provided for @cvUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Could not read that file. Please try another one.'**
  String get cvUnreadable;

  /// No description provided for @filePickerFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the file picker.'**
  String get filePickerFailed;

  /// No description provided for @applyNow.
  ///
  /// In en, this message translates to:
  /// **'Apply Now'**
  String get applyNow;

  /// No description provided for @appliedCheck.
  ///
  /// In en, this message translates to:
  /// **'Applied ✓'**
  String get appliedCheck;

  /// No description provided for @noLongerAccepting.
  ///
  /// In en, this message translates to:
  /// **'No longer accepting applications'**
  String get noLongerAccepting;

  /// No description provided for @aboutTheCompany.
  ///
  /// In en, this message translates to:
  /// **'About the Company'**
  String get aboutTheCompany;

  /// No description provided for @jobDescription.
  ///
  /// In en, this message translates to:
  /// **'Job Description'**
  String get jobDescription;

  /// No description provided for @requiredSkills.
  ///
  /// In en, this message translates to:
  /// **'Required Skills'**
  String get requiredSkills;

  /// No description provided for @contactInformation.
  ///
  /// In en, this message translates to:
  /// **'Contact information'**
  String get contactInformation;

  /// No description provided for @couldNotOpenNotification.
  ///
  /// In en, this message translates to:
  /// **'Could not open this notification.'**
  String get couldNotOpenNotification;

  /// No description provided for @newApplicationNotice.
  ///
  /// In en, this message translates to:
  /// **'You have a new application.'**
  String get newApplicationNotice;

  /// No description provided for @applicationStatusNotice.
  ///
  /// In en, this message translates to:
  /// **'Your application status was updated.'**
  String get applicationStatusNotice;

  /// No description provided for @viewAction.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get viewAction;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
