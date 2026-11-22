// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get app_name => 'Ezwitti';

  @override
  String get common_ok => 'موافق';

  @override
  String get common_yes => 'نعم';

  @override
  String get common_no => 'لا';

  @override
  String get common_cancel => 'إلغاء';

  @override
  String get common_retry => 'إعادة';

  @override
  String get common_loading => 'جاري التحميل';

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
}
