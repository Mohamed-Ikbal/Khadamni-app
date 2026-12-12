// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get offlineBanner => 'أنت غير متصل بالإنترنت. يتم عرض النتائج المحفوظة.';

  @override
  String opportunitiesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فرصة',
      many: '$count فرصة',
      few: '$count فرص',
      two: 'فرصتان',
      one: 'فرصة واحدة',
      zero: 'لا توجد فرص',
    );
    return '$_temp0';
  }

  @override
  String get exploreWhatsNext => 'اكتشف ما هو قادم';

  @override
  String get findYourNextOpportunity => 'اعثر على فرصتك\nالقادمة';

  @override
  String get discoverOpportunities => 'اكتشف فرصًا تناسب مهاراتك.';

  @override
  String get recommendedForYou => 'موصى بها لك';

  @override
  String get noOpportunitiesYet => 'لا توجد فرص بعد';

  @override
  String get noOpportunitiesMessage => 'عد قريبًا. ستظهر الإعلانات الجديدة هنا.';

  @override
  String get applicants => 'المتقدمون';

  @override
  String get noApplicantsYet => 'لا يوجد متقدمون بعد';

  @override
  String get noApplicantsMessage => 'ستظهر الطلبات الجديدة هنا.';

  @override
  String get viewCv => 'عرض السيرة الذاتية';

  @override
  String viewCvNamed(String fileName) {
    return 'عرض السيرة الذاتية · $fileName';
  }

  @override
  String get couldNotOpenCv => 'تعذّر فتح السيرة الذاتية.';

  @override
  String get skillsLabel => 'المهارات';

  @override
  String get coverMessageTitle => 'رسالة تعريفية';

  @override
  String get noCoverMessage => 'لا توجد رسالة تعريفية.';

  @override
  String get statusLabel => 'الحالة';

  @override
  String applicantStatusChanged(String name, String status) {
    return '$name: $status';
  }

  @override
  String get openProfile => 'فتح الملف الشخصي';

  @override
  String get viewDetails => 'عرض التفاصيل';

  @override
  String get searchOpportunitiesTitle => 'البحث عن الفرص';

  @override
  String get searchHint => 'المسمى الوظيفي أو المهارة أو كلمة مفتاحية';

  @override
  String get allLocations => 'جميع المواقع';

  @override
  String get allTypes => 'جميع الأنواع';

  @override
  String get noMatchesFound => 'لا توجد نتائج مطابقة';

  @override
  String get noMatchesMessage => 'جرّب كلمة مفتاحية أخرى أو أزل بعض عوامل التصفية.';

  @override
  String get clearFilters => 'مسح عوامل التصفية';

  @override
  String get pageNotFound => 'الصفحة غير موجودة';

  @override
  String get sessionExpired => 'انتهت صلاحية جلستك. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navSearch => 'بحث';

  @override
  String get navMyPosts => 'إعلاناتي';

  @override
  String get navProfile => 'الملف الشخصي';

  @override
  String get welcomeBack => 'مرحبًا بعودتك!';

  @override
  String get manageYourOpportunities => 'أدِر\nفرصك';

  @override
  String get addNewOpportunity => 'إضافة فرصة جديدة';

  @override
  String get recentPosts => 'أحدث الإعلانات';

  @override
  String get noPostsYet => 'لا توجد إعلانات بعد';

  @override
  String get noPostsHomeMessage => 'اضغط على \"إضافة فرصة جديدة\" لنشر أول إعلان لك.';

  @override
  String get noPostsMyPostsMessage => 'ستظهر هنا الفرص التي نشرتها.';

  @override
  String get addNewShort => '+ إضافة';

  @override
  String get postOptions => 'خيارات الإعلان';

  @override
  String get viewApplicants => 'عرض المتقدمين';

  @override
  String applicantsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count متقدم',
      many: '$count متقدمًا',
      few: '$count متقدمين',
      two: 'متقدمان',
      one: 'متقدم واحد',
      zero: 'لا يوجد متقدمون',
    );
    return '$_temp0';
  }

  @override
  String get editPost => 'تعديل الإعلان';

  @override
  String get closePost => 'إغلاق الإعلان (إيقاف التقديم)';

  @override
  String get reopenPost => 'إعادة فتح الإعلان';

  @override
  String get deletePost => 'حذف الإعلان';

  @override
  String get postUpdated => 'تم تحديث الإعلان.';

  @override
  String get postClosed => 'تم إغلاق الإعلان.';

  @override
  String get postReopened => 'تمت إعادة فتح الإعلان.';

  @override
  String get postDeleted => 'تم حذف الإعلان.';

  @override
  String get deletePostTitle => 'حذف هذا الإعلان؟';

  @override
  String deletePostMessage(String title, String applicants) {
    return 'سيتم حذف \"$title\" وكل طلبات التقديم عليه ($applicants). لا يمكن التراجع عن هذا الإجراء.';
  }

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get splashTagline => 'فرصتك القادمة تبدأ\nهنا.';

  @override
  String get getStarted => 'ابدأ الآن';

  @override
  String get logInToContinue => 'سجّل الدخول للمتابعة.';

  @override
  String get emailAddressLabel => 'عنوان البريد الإلكتروني';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get logIn => 'تسجيل الدخول';

  @override
  String get noAccountPrompt => 'ليس لديك حساب؟ ';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get haveAccountPrompt => 'لديك حساب بالفعل؟ ';

  @override
  String get joinHiring => 'انضم إلى Khadamni وابدأ التوظيف.';

  @override
  String get joinToday => 'انضم إلى Khadamni اليوم.';

  @override
  String get fullNameLabel => 'الاسم الكامل';

  @override
  String get phoneNumberLabel => 'رقم الهاتف';

  @override
  String get companyNameLabel => 'اسم الشركة';

  @override
  String get confirmPasswordLabel => 'تأكيد كلمة المرور';

  @override
  String get passwordsDoNotMatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get appNameOverline => 'KHADAMNI';

  @override
  String get chooseRoleTitle => 'أنشئ حسابك';

  @override
  String get chooseRoleSubtitle => 'اختر كيف تريد استخدام Khadamni.';

  @override
  String get roleSeekerTitle => 'أبحث عن عمل';

  @override
  String get roleSeekerSubtitle => 'اعثر على وظائف وفرص عمل حر.';

  @override
  String get roleEmployerTitle => 'أقوم بالتوظيف';

  @override
  String get roleEmployerSubtitle => 'انشر الفرص واعثر على مرشحين.';

  @override
  String get continueAction => 'متابعة';

  @override
  String get emailRequired => 'عنوان البريد الإلكتروني مطلوب';

  @override
  String get emailInvalid => 'أدخل عنوان بريد إلكتروني صالحًا';

  @override
  String get passwordRequired => 'كلمة المرور مطلوبة';

  @override
  String get passwordTooShort => 'استخدم 8 أحرف على الأقل';

  @override
  String get phoneInvalid => 'أدخل رقم هاتف صالحًا';

  @override
  String get fullNameRequired => 'الاسم الكامل مطلوب';

  @override
  String get companyNameRequired => 'اسم الشركة مطلوب';

  @override
  String get titleRequired => 'عنوان الوظيفة مطلوب';

  @override
  String get locationRequired => 'الموقع مطلوب';

  @override
  String get descriptionRequired => 'الوصف مطلوب';

  @override
  String get requiredSkillsRequired => 'المهارات المطلوبة إلزامية';

  @override
  String get applyTitle => 'التقدّم للفرصة';

  @override
  String get applicantFullNameLabel => 'الاسم الكامل للمتقدّم';

  @override
  String get applicantEmailLabel => 'البريد الإلكتروني للمتقدّم';

  @override
  String get cvUploadLabel => 'رفع السيرة الذاتية';

  @override
  String get coverMessageLabel => 'رسالة تعريفية (اختيارية)';

  @override
  String get coverMessageHint => 'أخبر صاحب العمل لماذا أنت مناسب لهذه الفرصة…';

  @override
  String get submitApplication => 'إرسال الطلب';

  @override
  String get applicationSent => 'تم إرسال الطلب!';

  @override
  String applicationSentBody(String company, String title) {
    return 'ستراجع $company طلبك لفرصة $title وستتواصل معك عبر البريد الإلكتروني.';
  }

  @override
  String get applyDone => 'تم';

  @override
  String get cvUploadPrompt => 'ارفع سيرتك الذاتية';

  @override
  String get cvUploadHint => 'PDF أو DOC أو DOCX · الحد الأقصى 5 ميغابايت';

  @override
  String cvTapToChange(String size) {
    return '$size · اضغط للتغيير';
  }

  @override
  String get removeFile => 'إزالة الملف';

  @override
  String get cvMissing => 'يرجى رفع سيرتك الذاتية.';

  @override
  String get cvInvalidType => 'يرجى اختيار ملف PDF أو DOC أو DOCX.';

  @override
  String get cvTooLarge => 'الملف كبير جدًا (الحد الأقصى 5 ميغابايت).';

  @override
  String get cvUnreadable => 'تعذّرت قراءة هذا الملف. يرجى اختيار ملف آخر.';

  @override
  String get filePickerFailed => 'تعذّر فتح أداة اختيار الملفات.';

  @override
  String get applyNow => 'قدّم الآن';

  @override
  String get appliedCheck => 'تم التقديم ✓';

  @override
  String get noLongerAccepting => 'لم يعد يقبل الطلبات';

  @override
  String get aboutTheCompany => 'نبذة عن الشركة';

  @override
  String get jobDescription => 'وصف الوظيفة';

  @override
  String get requiredSkills => 'المهارات المطلوبة';

  @override
  String get contactInformation => 'معلومات الاتصال';

  @override
  String get couldNotOpenNotification => 'تعذّر فتح هذا الإشعار.';

  @override
  String get newApplicationNotice => 'لديك طلب جديد.';

  @override
  String get applicationStatusNotice => 'تم تحديث حالة طلبك.';

  @override
  String get viewAction => 'عرض';
}
