// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get tryAgain => 'Try again';

  @override
  String get offlineBanner => 'You\'re offline. Showing saved results.';

  @override
  String opportunitiesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opportunities',
      one: '1 opportunity',
    );
    return '$_temp0';
  }

  @override
  String get exploreWhatsNext => 'EXPLORE WHAT\'S NEXT';

  @override
  String get findYourNextOpportunity => 'Find Your Next\nOpportunity';

  @override
  String get discoverOpportunities => 'Discover opportunities that match your skills.';

  @override
  String get recommendedForYou => 'Recommended for You';

  @override
  String get noOpportunitiesYet => 'No opportunities yet';

  @override
  String get noOpportunitiesMessage => 'Check back soon. New posts appear here.';

  @override
  String get applicants => 'Applicants';

  @override
  String get noApplicantsYet => 'No applicants yet';

  @override
  String get noApplicantsMessage => 'New applications will appear here.';

  @override
  String get viewCv => 'View CV';

  @override
  String viewCvNamed(String fileName) {
    return 'View CV · $fileName';
  }

  @override
  String get couldNotOpenCv => 'Could not open the CV.';

  @override
  String get skillsLabel => 'Skills';

  @override
  String get coverMessageTitle => 'Cover message';

  @override
  String get noCoverMessage => 'No cover message.';

  @override
  String get statusLabel => 'Status';

  @override
  String applicantStatusChanged(String name, String status) {
    return '$name: $status';
  }

  @override
  String get openProfile => 'Open profile';

  @override
  String get viewDetails => 'View Details';

  @override
  String get searchOpportunitiesTitle => 'Search Opportunities';

  @override
  String get searchHint => 'Job title, skill or keyword';

  @override
  String get allLocations => 'All locations';

  @override
  String get allTypes => 'All types';

  @override
  String get noMatchesFound => 'No matches found';

  @override
  String get noMatchesMessage => 'Try another keyword or remove some filters.';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get pageNotFound => 'Page not found';

  @override
  String get sessionExpired => 'Your session has expired. Please log in again.';

  @override
  String get navHome => 'Home';

  @override
  String get navSearch => 'Search';

  @override
  String get navMyPosts => 'My Posts';

  @override
  String get navProfile => 'Profile';

  @override
  String get welcomeBack => 'WELCOME BACK!';

  @override
  String get manageYourOpportunities => 'Manage Your\nOpportunities';

  @override
  String get addNewOpportunity => 'Add New Opportunity';

  @override
  String get recentPosts => 'Recent Posts';

  @override
  String get noPostsYet => 'No posts yet';

  @override
  String get noPostsHomeMessage => 'Tap \"Add New Opportunity\" to publish your first post.';

  @override
  String get noPostsMyPostsMessage => 'Your published opportunities will appear here.';

  @override
  String get addNewShort => '+ Add New';

  @override
  String get postOptions => 'Post options';

  @override
  String get viewApplicants => 'View applicants';

  @override
  String applicantsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count applicants',
      one: '1 applicant',
    );
    return '$_temp0';
  }

  @override
  String get editPost => 'Edit post';

  @override
  String get closePost => 'Close post (stop applications)';

  @override
  String get reopenPost => 'Reopen post';

  @override
  String get deletePost => 'Delete post';

  @override
  String get postUpdated => 'Post updated.';

  @override
  String get postClosed => 'Post closed.';

  @override
  String get postReopened => 'Post reopened.';

  @override
  String get postDeleted => 'Post deleted.';

  @override
  String get deletePostTitle => 'Delete this post?';

  @override
  String deletePostMessage(String title, String applicants) {
    return 'This removes \"$title\" and its $applicants. This cannot be undone.';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get splashTagline => 'Your next opportunity starts\nhere.';

  @override
  String get getStarted => 'Get Started';

  @override
  String get logInToContinue => 'Log in to continue.';

  @override
  String get emailAddressLabel => 'Email Address';

  @override
  String get passwordLabel => 'Password';

  @override
  String get logIn => 'Log In';

  @override
  String get noAccountPrompt => 'Don\'t have an account? ';

  @override
  String get createAccount => 'Create Account';

  @override
  String get haveAccountPrompt => 'Already have an account? ';

  @override
  String get joinHiring => 'Join Khadamni and start hiring.';

  @override
  String get joinToday => 'Join Khadamni today.';

  @override
  String get fullNameLabel => 'Full Name';

  @override
  String get phoneNumberLabel => 'Phone Number';

  @override
  String get companyNameLabel => 'Company Name';

  @override
  String get confirmPasswordLabel => 'Confirm Password';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get appNameOverline => 'KHADAMNI';

  @override
  String get chooseRoleTitle => 'Create Your Account';

  @override
  String get chooseRoleSubtitle => 'Choose how you want to use Khadamni.';

  @override
  String get roleSeekerTitle => 'I\'m Looking for a Job';

  @override
  String get roleSeekerSubtitle => 'Find jobs and freelance opportunities.';

  @override
  String get roleEmployerTitle => 'I\'m Hiring';

  @override
  String get roleEmployerSubtitle => 'Post opportunities and find candidates.';

  @override
  String get continueAction => 'Continue';

  @override
  String get emailRequired => 'Email address is required';

  @override
  String get emailInvalid => 'Enter a valid email address';

  @override
  String get passwordRequired => 'Password is required';

  @override
  String get passwordTooShort => 'Use at least 8 characters';

  @override
  String get phoneInvalid => 'Enter a valid phone number';

  @override
  String get fullNameRequired => 'Full name is required';

  @override
  String get companyNameRequired => 'Company name is required';

  @override
  String get titleRequired => 'Title is required';

  @override
  String get locationRequired => 'Location is required';

  @override
  String get descriptionRequired => 'Description is required';

  @override
  String get requiredSkillsRequired => 'Required skills is required';

  @override
  String get applyTitle => 'Apply for Opportunity';

  @override
  String get applicantFullNameLabel => 'Applicant\'s Full Name';

  @override
  String get applicantEmailLabel => 'Applicant\'s Email Address';

  @override
  String get cvUploadLabel => 'CV upload';

  @override
  String get coverMessageLabel => 'Optional Cover Message';

  @override
  String get coverMessageHint => 'Tell the employer why you are a good fit…';

  @override
  String get submitApplication => 'Submit Application';

  @override
  String get applicationSent => 'Application sent!';

  @override
  String applicationSentBody(String company, String title) {
    return '$company will review your application for $title and contact you by email.';
  }

  @override
  String get applyDone => 'Done';

  @override
  String get cvUploadPrompt => 'Upload your CV';

  @override
  String get cvUploadHint => 'PDF, DOC or DOCX · max 5 MB';

  @override
  String cvTapToChange(String size) {
    return '$size · Tap to change';
  }

  @override
  String get removeFile => 'Remove file';

  @override
  String get cvMissing => 'Please upload your CV.';

  @override
  String get cvInvalidType => 'Please choose a PDF, DOC or DOCX file.';

  @override
  String get cvTooLarge => 'File is too large (max 5 MB).';

  @override
  String get cvUnreadable => 'Could not read that file. Please try another one.';

  @override
  String get filePickerFailed => 'Could not open the file picker.';

  @override
  String get applyNow => 'Apply Now';

  @override
  String get appliedCheck => 'Applied ✓';

  @override
  String get noLongerAccepting => 'No longer accepting applications';

  @override
  String get aboutTheCompany => 'About the Company';

  @override
  String get jobDescription => 'Job Description';

  @override
  String get requiredSkills => 'Required Skills';

  @override
  String get contactInformation => 'Contact information';

  @override
  String get couldNotOpenNotification => 'Could not open this notification.';

  @override
  String get newApplicationNotice => 'You have a new application.';

  @override
  String get applicationStatusNotice => 'Your application status was updated.';

  @override
  String get viewAction => 'View';
}
