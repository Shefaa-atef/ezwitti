// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get app_name => 'عزوتي';

  @override
  String get common_ok => 'موافق';

  @override
  String get common_yes => 'نعم';

  @override
  String get common_no => 'لا';

  @override
  String get common_cancel => 'إلغاء';

  @override
  String get common_retry => 'إعادة المحاولة';

  @override
  String get common_loading => 'جارٍ التحميل';

  @override
  String get common_error => 'خطأ';

  @override
  String get common_noDataAvailable => 'لا توجد بيانات';

  @override
  String get common_somethingWentWrong => 'حدث خطأ. يرجى المحاولة مرة أخرى.';

  @override
  String get common_noInternet => 'لا يوجد اتصال بالإنترنت';

  @override
  String get common_settings => 'الإعدادات';

  @override
  String get common_done => 'تم';

  @override
  String get error_noInternet => 'لا يوجد اتصال بالإنترنت';

  @override
  String get error_checkInternetTryAgain =>
      'يرجى التحقق من اتصال الإنترنت ثم المحاولة مرة أخرى.';

  @override
  String get error_nothingToShow =>
      'لا يوجد شيء للعرض الآن. اسحب للتحديث أو حاول مرة أخرى لاحقاً.';

  @override
  String get error_sessionExpired =>
      'انتهت صلاحية الجلسة. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get error_dataNotFound => 'لم يتم العثور على البيانات المطلوبة.';

  @override
  String get error_conflictRefresh =>
      'هذا الإجراء يتعارض مع بيانات موجودة. يرجى التحديث ثم المحاولة مرة أخرى.';

  @override
  String get error_checkInputTryAgain =>
      'يرجى التحقق من البيانات المدخلة ثم المحاولة مرة أخرى.';

  @override
  String get error_serverTimeout =>
      'استغرق الخادم وقتاً طويلاً في الاستجابة. يرجى المحاولة مرة أخرى.';

  @override
  String get error_requestTimeout =>
      'انتهت مهلة الطلب. يرجى المحاولة مرة أخرى.';

  @override
  String get validation_fillAllFields => 'يرجى ملء جميع الحقول';

  @override
  String get validation_invalidEmail => 'يرجى إدخال بريد إلكتروني صحيح';

  @override
  String get validation_invalidPhone => 'يرجى إدخال رقم هاتف صحيح';

  @override
  String get validation_passwordEmpty => 'كلمة المرور لا يمكن أن تكون فارغة';

  @override
  String get auth_signIn => 'تسجيل الدخول';

  @override
  String get auth_signUp => 'إنشاء حساب';

  @override
  String get auth_password => 'كلمة المرور';

  @override
  String get auth_forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get items_title => 'العناصر';

  @override
  String get items_noItems => 'لا توجد عناصر';

  @override
  String get items_itemNotFound => 'لم يتم العثور على العنصر';

  @override
  String get items_itemTitlePrefix => 'العنصر';

  @override
  String get home_title => 'الرئيسية';

  @override
  String get home_openItems => 'فتح العناصر';

  @override
  String get home_widgetsShowcase => 'معرض الواجهات';

  @override
  String get route_missingItemId => 'معرّف العنصر مفقود';

  @override
  String get route_notFound => '404 - الصفحة غير موجودة';

  @override
  String get foundation_ready => 'هيكل التطبيق جاهز';

  @override
  String get welcomeHeading => 'كلنا عازمون، وكلنا معزومون';

  @override
  String get welcomeMessage => 'ادعُ غيرك إلى وجبة، أو كن معزومًا.';

  @override
  String get discoverHeading => 'عزومتك أقرب مما تتخيّل';

  @override
  String get discoverMessage => 'اكتشف المطاعم المشاركة بالقرب منك.';

  @override
  String get simpleHeading => 'وجبة بمحبة، دون تعقيد';

  @override
  String get simpleMessage => 'اختر مطعمًا، ثم قدّم عزومة أو اختر وجبتك.';

  @override
  String get nextLabel => 'التالي';

  @override
  String get startLabel => 'ابدأ';

  @override
  String get skipLabel => 'تجاوز';

  @override
  String get chooseRole => 'كيف تودّ الانضمام؟';

  @override
  String get roleSponsor => 'عازم';

  @override
  String get roleGuest => 'معزوم';

  @override
  String get roleRestaurant => 'مطعم';

  @override
  String get roleSponsorHint => 'أدعو غيري إلى وجبة.';

  @override
  String get roleGuestHint => 'أختار وجبة متاحة.';

  @override
  String get roleRestaurantHint => 'أقدّم وجبات عبر عزوتي.';

  @override
  String get languageLabel => 'اللغة';

  @override
  String get demoLabel => 'عرض تجريبي';

  @override
  String get demoDisclaimer => 'البيانات والمدفوعات والرموز توضيحية.';

  @override
  String get helloLabel => 'أهلًا بك';

  @override
  String get chooseRestaurant => 'اختر مطعمًا';

  @override
  String get inviteMeal => 'ادعُ إلى وجبة';

  @override
  String get nearbyLabel => 'مطاعم قريبة';

  @override
  String get viewAll => 'عرض الكل';

  @override
  String get restaurantsLabel => 'المطاعم';

  @override
  String get mapLabel => 'الخريطة';

  @override
  String get listLabel => 'القائمة';

  @override
  String get searchRestaurants => 'ابحث عن مطعم أو منطقة';

  @override
  String get availableNow => 'متاح الآن';

  @override
  String get allRestaurants => 'الكل';

  @override
  String get originalRestaurants => 'مطاعم عزوتي';

  @override
  String get originalBadge => 'عزوتي';

  @override
  String get openNow => 'مفتوح الآن';

  @override
  String get closedNow => 'مغلق الآن';

  @override
  String availableCount(String count) {
    return 'المتاح: $count';
  }

  @override
  String remainingCount(String count) {
    return 'المتبقي: $count';
  }

  @override
  String get mealPrice => 'سعر الوجبة';

  @override
  String get currencyJod => 'د.أ';

  @override
  String get kilometers => 'كم';

  @override
  String get uniformPrice => 'جميع الوجبات بسعر موحّد لهذا المطعم.';

  @override
  String get menuTitle => 'الوجبات';

  @override
  String get unavailableMeal => 'غير متاحة حاليًا';

  @override
  String get chooseMeal => 'اختر وجبتك';

  @override
  String get issueCode => 'إصدار رمز العزومة';

  @override
  String get selectedMeal => 'تم الاختيار';

  @override
  String get quantityLabel => 'عدد الوجبات';

  @override
  String get totalLabel => 'الإجمالي';

  @override
  String get continueLabel => 'متابعة';

  @override
  String get payRestaurant => 'ادفع للمطعم مباشرة';

  @override
  String get paymentInstructions =>
      'الدفع خارج التطبيق. يفعّل المطعم رمز التأكيد بعد استلام المبلغ، ثم تمسحه لتسجيل العزومة.';

  @override
  String get paymentReceived => 'تأكدتُ من استلام المبلغ';

  @override
  String get activateSponsorCode => 'تفعيل رمز التأكيد';

  @override
  String get simulatePayment => 'محاكاة تأكيد المطعم';

  @override
  String get scanSponsorCode => 'مسح رمز المطعم';

  @override
  String get scanGuestCode => 'مسح رمز المعزوم';

  @override
  String get confirmSponsorship => 'تأكيد عزومة';

  @override
  String get codeTitle => 'رمز عزومتك';

  @override
  String get codeExpired => 'انتهت صلاحية الرمز';

  @override
  String get renewCode => 'إصدار رمز جديد';

  @override
  String get showCode => 'عرض الرمز';

  @override
  String get expiresLabel => 'الوقت المتبقي';

  @override
  String get qrInstructions => 'اعرض الرمز على موظف المطعم لاستلام وجبتك.';

  @override
  String get sponsorQrInstructions =>
      'يمسح العازم هذا الرمز لتسجيل الوجبات بعد تأكيد الدفع.';

  @override
  String get simulateRedemption => 'محاكاة استلام الوجبة';

  @override
  String get simulateSponsorScan => 'محاكاة مسح العازم للرمز';

  @override
  String get successSponsorship => 'سُجّلت العزومة';

  @override
  String get successRedemption => 'بالهناء والشفاء';

  @override
  String get homeLabel => 'الرئيسية';

  @override
  String get myInvitations => 'عزوماتي';

  @override
  String get historyLabel => 'السجل';

  @override
  String get profileLabel => 'حسابي';

  @override
  String get settingsLabel => 'الإعدادات';

  @override
  String get changeRole => 'تبديل الدور التجريبي';

  @override
  String get restaurantBalance => 'الوجبات المتاحة';

  @override
  String get restaurantActions => 'عمليات المطعم';

  @override
  String get noActiveCode => 'لا يوجد رمز حاليًا';

  @override
  String get noActiveCodeHint => 'اختر وجبة من أحد المطاعم أولًا.';

  @override
  String get viewRestaurants => 'استعرض المطاعم';

  @override
  String get emptyHistory => 'لا توجد عمليات بعد';

  @override
  String get emptyHistoryHint => 'ستظهر عمليات هذه التجربة هنا.';

  @override
  String get emptyResults => 'لا توجد نتائج';

  @override
  String get clearSearch => 'مسح البحث والتصفية';

  @override
  String get backendPending =>
      'هذه نسخة واجهة تجريبية. لم يُربط الحساب أو الدفع بخادم حقيقي بعد.';

  @override
  String get guestAllowanceNote => 'رصيدك للفترة الحالية.';

  @override
  String get sponsorHistoryLabel => 'عزومة مقدّمة';

  @override
  String get redemptionHistoryLabel => 'وجبة مستلمة';

  @override
  String get demoMapCaption => 'خريطة توضيحية لعمّان';

  @override
  String get noMeals => 'لا توجد وجبات متاحة';

  @override
  String get errorExpiredCode => 'انتهت صلاحية الرمز. أصدر رمزًا جديدًا.';

  @override
  String get errorUsedCode => 'استُخدم هذا الرمز من قبل.';

  @override
  String get errorInvalidCode => 'الرمز غير صالح لهذه العملية.';

  @override
  String get errorWrongRestaurant => 'هذا الرمز مخصّص لمطعم آخر.';

  @override
  String get errorNoInventory => 'لا توجد وجبات متاحة في هذا المطعم.';

  @override
  String get errorNoAllowance => 'استُخدم رصيد هذه الفترة بالكامل.';

  @override
  String get errorMealUnavailable => 'لم تعد الوجبة متاحة. اختر وجبة أخرى.';

  @override
  String get errorPaymentUnconfirmed => 'أكّد استلام المبلغ أولًا.';

  @override
  String get errorQuantity => 'اختر عددًا من ١ إلى ٥٠ وجبة.';

  @override
  String get confirmLabel => 'تأكيد';

  @override
  String get mealServed => 'تم تقديم الوجبة';

  @override
  String get restaurantScanHint =>
      'أنشئ رمز وجبة من العرض الخاص بالمعزوم لتجربة المسح.';

  @override
  String get fixedPriceHint => 'السعر ثابت لجميع وجبات المطعم.';

  @override
  String get increaseLabel => 'زيادة';

  @override
  String get decreaseLabel => 'إنقاص';

  @override
  String get scanLabel => 'المسح';

  @override
  String get simulateGuestScan => 'محاكاة مسح رمز المعزوم';
}
