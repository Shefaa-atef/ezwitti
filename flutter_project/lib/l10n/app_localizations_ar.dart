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
  String get currencyOmr => 'ر.ع';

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
  String get paymentInstructions => 'يتم الدفع في المطعم، خارج التطبيق.';

  @override
  String get paymentReceived => 'تأكدتُ من استلام المبلغ';

  @override
  String get activateSponsorCode => 'تفعيل رمز التأكيد';

  @override
  String get simulatePayment => 'تأكيد المطعم';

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
  String get simulateRedemption => 'تأكيد الاستلام';

  @override
  String get simulateSponsorScan => 'تم مسح الرمز من العازم';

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
  String get changeRole => 'نوع الحساب';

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
  String get emptyHistoryHint => 'ستظهر عملياتك هنا.';

  @override
  String get emptyResults => 'لا توجد نتائج';

  @override
  String get clearSearch => 'مسح البحث والتصفية';

  @override
  String get guestAllowanceNote => 'رصيدك للفترة الحالية.';

  @override
  String get sponsorHistoryLabel => 'عزومة مقدّمة';

  @override
  String get redemptionHistoryLabel => 'وجبة مستلمة';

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
  String get restaurantScanHint => 'ضع رمز المعزوم داخل الإطار.';

  @override
  String get fixedPriceHint => 'السعر ثابت لجميع وجبات المطعم.';

  @override
  String get increaseLabel => 'زيادة';

  @override
  String get decreaseLabel => 'إنقاص';

  @override
  String get scanLabel => 'المسح';

  @override
  String get simulateGuestScan => 'مسح رمز المعزوم';

  @override
  String get showAllOnMap => 'عرض كل المطاعم';

  @override
  String get mapOffline =>
      'تحتاج الخريطة إلى اتصال بالإنترنت. القائمة متاحة دائمًا.';

  @override
  String get mealsLeftLabel => 'وجبات متبقية لهذه الفترة';

  @override
  String restaurantsCount(String count) {
    return 'المطاعم المشاركة · $count';
  }

  @override
  String get statInvited => 'وجبات قدّمتها';

  @override
  String get statAvailable => 'وجبات جاهزة الآن';

  @override
  String get statRestaurants => 'مطاعم';

  @override
  String get statReceived => 'وجبات استلمتها';

  @override
  String get statServed => 'وجبات قُدّمت';

  @override
  String get todayMeals => 'على السفرة اليوم';

  @override
  String get locationLabel => 'الموقع';

  @override
  String get recentActivity => 'آخر النشاطات';

  @override
  String get memberSince => 'عضو في عزوتي';

  @override
  String get onboardSponsorTitle => 'عزومتك تصل إلى من يحتاجها';

  @override
  String get onboardSponsorMessage =>
      'اختر المطعم وعدد الوجبات، وادفع للمطعم مباشرة.';

  @override
  String get onboardRestaurantTitle => 'مطبخك في قلب العزومة';

  @override
  String get onboardRestaurantMessage =>
      'استقبل العزومات وقدّم كل وجبة بمسحة واحدة.';

  @override
  String get accountSection => 'الحساب';

  @override
  String get personalInfo => 'المعلومات الشخصية';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get phoneNumber => 'رقم الهاتف';

  @override
  String get emailAddress => 'البريد الإلكتروني';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get changesSaved => 'تم حفظ التغييرات';

  @override
  String get nameRequired => 'أدخل اسمك';

  @override
  String get addYourName => 'أضف اسمك';

  @override
  String get optionalLabel => 'اختياري';

  @override
  String get notificationsLabel => 'الإشعارات';

  @override
  String get notifyCodes => 'تذكير برموز الوجبات';

  @override
  String get notifyCodesHint => 'تذكير قبل انتهاء صلاحية الرمز.';

  @override
  String get notifyActivity => 'تحديثات العزومات والاستلام';

  @override
  String get notifyActivityHint => 'عند تأكيد وجبة أو استلامها.';

  @override
  String get notifyNearby => 'مطاعم جديدة قريبة';

  @override
  String get notifyNearbyHint => 'عند انضمام مطعم بالقرب منك.';

  @override
  String get privacyLabel => 'الخصوصية والبيانات';

  @override
  String get anonymousGiving => 'العزومة دون ذكر اسمي';

  @override
  String get anonymousGivingHint => 'لا يرى المطعم أو المعزوم اسمك أبدًا.';

  @override
  String get shareFirstName => 'إظهار اسمي الأول للمطعم';

  @override
  String get shareFirstNameHint => 'فقط عند استلام الوجبة.';

  @override
  String get clearHistory => 'مسح سجل النشاط';

  @override
  String get clearHistoryHint => 'يحذف النشاطات السابقة من هذا الجهاز.';

  @override
  String get historyCleared => 'تم مسح سجل النشاط';

  @override
  String get dangerZone => 'حذف الحساب';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get deleteAccountHint => 'يحذف ملفك وإعداداتك ونشاطك نهائيًا.';

  @override
  String get deleteAccountTitle => 'حذف حسابك؟';

  @override
  String get deleteAccountBody =>
      'سيُحذف اسمك وبيانات التواصل والإعدادات والنشاط من هذا الجهاز، ويتوقف أي رمز فعّال. لا يمكن التراجع عن ذلك.';

  @override
  String deleteConfirmPrompt(String word) {
    return 'اكتب «$word» للتأكيد';
  }

  @override
  String get deleteConfirmWord => 'حذف';

  @override
  String get accountDeleted => 'تم حذف حسابك';

  @override
  String get supportLabel => 'المساعدة والدعم';

  @override
  String get helpFaq => 'المساعدة والأسئلة الشائعة';

  @override
  String get termsOfUse => 'شروط الاستخدام';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get aboutApp => 'عن عزوتي';

  @override
  String get aboutBody =>
      'تساعد عزوتي الجيران على مشاركة الوجبات بكرامة. يدفع العازم للمطاعم المشاركة مباشرة، ويختار المعزوم طبقه ويستلمه برمز قصير الصلاحية.';

  @override
  String versionLabel(String version) {
    return 'الإصدار $version';
  }

  @override
  String get logOut => 'تسجيل الخروج';

  @override
  String get logOutTitle => 'تسجيل الخروج من عزوتي؟';

  @override
  String get logOutBody =>
      'ستنتهي جلستك الحالية، ويبقى ملفك وإعداداتك على هذا الجهاز.';

  @override
  String get faq1Q => 'ما هي عزوتي؟';

  @override
  String get faq1A =>
      'تربط عزوتي من يريد دعوة غيره إلى وجبة بمن يرحّب بها، عبر مطاعم مشاركة.';

  @override
  String get faq2Q => 'كيف يدفع العازم؟';

  @override
  String get faq2A =>
      'يدفع العازم للمطعم مباشرة، ثم يؤكد المطعم استلام المبلغ، ويمسح العازم رمز التأكيد أو يكتبه لتسجيل الوجبات.';

  @override
  String get faq3Q => 'كيف أستلم وجبتي؟';

  @override
  String get faq3A =>
      'اختر مطعمًا وطبقًا، ثم اعرض رمزك. يمسحه الموظف أو يكتب الأحرف الستة المطبوعة أسفل رمز QR.';

  @override
  String get faq4Q => 'لماذا انتهت صلاحية رمزي؟';

  @override
  String get faq4A =>
      'تبقى الرموز صالحة خمس دقائق حتى لا تُشارك أو يُعاد استخدامها. يمكنك طلب رمز جديد في أي وقت.';

  @override
  String get faq5Q => 'من يمكنه رؤية اسمي؟';

  @override
  String get faq5A =>
      'لا أحد افتراضيًا. تختار من «الخصوصية والبيانات» إن كان المطعم يرى اسمك الأول عند الاستلام.';

  @override
  String get termsBody =>
      'استخدام عزوتي\n\nتربط عزوتي بين العازمين والمعزومين والمطاعم المشاركة. يُعدّ المطعم كل وجبة ويقدّمها ويتحمّل مسؤولية جودتها.\n\nالدفع\n\nيدفع العازم للمطعم مباشرة خارج التطبيق، ولا تُسجَّل العزومة إلا بعد أن يؤكد المطعم استلام المبلغ.\n\nالرموز\n\nكل رمز شخصي، ويُستخدم مرة واحدة، وتنتهي صلاحيته بعد خمس دقائق. لا تشارك الرموز ولا تنسخها.\n\nالاستخدام العادل\n\nيستخدم المعزوم رصيده لوجباته فقط، وقد يُغلق الحساب عند إساءة استخدام الرموز أو الرصيد.';

  @override
  String get privacyBody =>
      'ما نحتفظ به\n\nيُحفظ اسمك ورقم هاتفك وبريدك وخيارات الإشعارات والخصوصية على هذا الجهاز، وكذلك سجل نشاطك.\n\nما يراه المطعم\n\nيرى المطعم رمز الوجبة والطبق والعدد، ولا يرى اسمك الأول إلا إذا سمحت بذلك. ولا يُذكر اسم العازم الذي يختار العزومة دون اسم.\n\nتحكّمك\n\nيمكنك تعديل بياناتك أو مسح سجل نشاطك أو حذف حسابك في أي وقت من «الخصوصية والبيانات».';

  @override
  String get enterCodeManually => 'إدخال الرمز يدويًا';

  @override
  String get enterCodeTitle => 'أدخل الرمز';

  @override
  String get enterCodeHint => 'اكتب الأحرف الستة المطبوعة أسفل رمز QR.';

  @override
  String get codeLabel => 'الرمز';

  @override
  String get submitCode => 'تأكيد الرمز';

  @override
  String get orLabel => 'أو';

  @override
  String signUpTitle(String role) {
    return 'أنشئ حسابك كـ$role';
  }

  @override
  String get signUpSubtitle => 'يستغرق أقل من دقيقة.';

  @override
  String get logInTitle => 'أهلًا بعودتك';

  @override
  String logInSubtitle(String role) {
    return 'سجّل الدخول للمتابعة بصفتك $role.';
  }

  @override
  String get passwordTooShort => 'استخدم ٨ أحرف على الأقل';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get agreePrefix => 'أوافق على';

  @override
  String get andLabel => 'و';

  @override
  String get termsRequired => 'وافق على الشروط للمتابعة';

  @override
  String get haveAccount => 'لديك حساب؟';

  @override
  String get noAccount => 'جديد في عزوتي؟';

  @override
  String get payStep1 => 'ادفع المبلغ الإجمالي لصندوق المطعم.';

  @override
  String get payStep2 => 'يؤكد الموظف الدفع ويعرض عليك رمزًا.';

  @override
  String get payStep3 => 'امسح الرمز أو اكتبه لتسجيل وجباتك.';

  @override
  String get sponsorScanHint => 'ضع الرمز الذي يعرضه المطعم داخل الإطار.';

  @override
  String allowanceOf(String left, String total) {
    return '$left من $total';
  }

  @override
  String get errorNotConfigured => 'الخدمة غير مهيّأة بعد. حاول لاحقًا.';

  @override
  String get errorInvalidCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get errorEmailInUse =>
      'يوجد حساب بهذا البريد. سجّل الدخول بدلًا من ذلك.';

  @override
  String get errorWeakPassword => 'اختر كلمة مرور أقوى.';

  @override
  String get errorConfirmEmail =>
      'أكّد بريدك من الرسالة المرسلة إليك، ثم سجّل الدخول.';

  @override
  String get errorTooManyRequests =>
      'محاولات كثيرة. انتظر قليلًا ثم حاول مجددًا.';

  @override
  String get waitingForScan => 'بانتظار مسح الرمز…';

  @override
  String get resetEmailSent =>
      'إن كان لهذا البريد حساب، فستصلك رسالة لإعادة تعيين كلمة المرور.';

  @override
  String get manageMenu => 'إدارة قوائم الطعام';

  @override
  String get manageMenuHint => 'القوائم والوجبات';

  @override
  String get menusTitle => 'قوائم الطعام';

  @override
  String get newMenu => 'قائمة جديدة';

  @override
  String get editMenu => 'تعديل القائمة';

  @override
  String get noMenusTitle => 'لا توجد قوائم بعد';

  @override
  String get noMenusBody => 'أنشئ قائمة، ثم أضف وجباتك إليها.';

  @override
  String get menuActive => 'ظاهرة';

  @override
  String get menuInactive => 'مخفية';

  @override
  String get allMeals => 'كل الوجبات';

  @override
  String get allMealsHint => 'أضف وجباتك أو عدّلها أو أوقفها مؤقتًا';

  @override
  String get nameArLabel => 'الاسم بالعربية';

  @override
  String get nameEnLabel => 'الاسم بالإنجليزية';

  @override
  String get descriptionArLabel => 'الوصف بالعربية';

  @override
  String get descriptionEnLabel => 'الوصف بالإنجليزية';

  @override
  String get fieldOptional => 'اختياري';

  @override
  String get fieldRequired => 'مطلوب';

  @override
  String get menuActiveLabel => 'إظهار هذه القائمة';

  @override
  String get menuActiveHint => 'أوقف هذا الخيار لإخفاء القائمة دون حذفها.';

  @override
  String get saveLabel => 'حفظ';

  @override
  String get deleteLabel => 'حذف';

  @override
  String get deleteMenu => 'حذف القائمة';

  @override
  String get deleteMenuTitle => 'حذف هذه القائمة؟';

  @override
  String get deleteMenuBody =>
      'تُحذف القائمة فقط، وتبقى وجباتها في قائمة وجباتك.';

  @override
  String get menuMeals => 'وجبات هذه القائمة';

  @override
  String get addMealToMenu => 'إضافة وجبة';

  @override
  String get noMenuMealsTitle => 'هذه القائمة فارغة';

  @override
  String get noMenuMealsBody => 'أضف وجبات من قائمة وجباتك.';

  @override
  String get removeFromMenu => 'إزالة من القائمة';

  @override
  String get pickMealTitle => 'اختر وجبة';

  @override
  String get allMealsOnMenu => 'كل الوجبات موجودة في هذه القائمة.';

  @override
  String get createMealInstead => 'إنشاء وجبة جديدة';

  @override
  String get mealsTitle => 'الوجبات';

  @override
  String get newMeal => 'وجبة جديدة';

  @override
  String get editMeal => 'تعديل الوجبة';

  @override
  String get noMealsTitle => 'لا توجد وجبات بعد';

  @override
  String get noMealsBody => 'أنشئ أول وجبة.';

  @override
  String get mealsListLiveNote =>
      'تظهر هنا الوجبات الموجودة في قوائمك والوجبات التي أضفتها في هذه الجلسة.';

  @override
  String get slugLabel => 'الرمز المختصر';

  @override
  String get slugHint => 'أحرف إنجليزية صغيرة وأرقام وشرطات، مثل falafel-wrap';

  @override
  String get slugInvalid => 'استخدم أحرفًا إنجليزية صغيرة وأرقامًا وشرطات فقط.';

  @override
  String get mealPhoto => 'الصورة';

  @override
  String get mealAvailableLabel => 'متوفرة';

  @override
  String get mealAvailableHint =>
      'أوقفها عند نفاد الوجبة، فلا يستطيع المعزوم اختيارها.';

  @override
  String get mealUnavailableTag => 'غير متوفرة';

  @override
  String get deleteMeal => 'حذف الوجبة';

  @override
  String get deleteMealTitle => 'حذف هذه الوجبة؟';

  @override
  String get deleteMealBody =>
      'ستُزال من كل القوائم. لا يمكن حذف الوجبات التي لها عزومات أو رموز وجبات.';

  @override
  String get errorMealHasActivity =>
      'لهذه الوجبة عزومات أو رموز وجبات، لذلك لا يمكن تعديلها أو حذفها.';

  @override
  String get errorAlreadyOnMenu => 'هذه الوجبة موجودة في القائمة.';

  @override
  String get errorForbidden => 'يمكن لحساب هذا المطعم فقط تنفيذ هذا الإجراء.';

  @override
  String get restaurantNotLinkedTitle => 'المطعم غير مرتبط بعد';

  @override
  String get restaurantNotLinkedHint =>
      'حسابك غير مرتبط بمطعم حتى الآن. سيتم توفير عملية انضمام المطاعم قريبًا.';
}
