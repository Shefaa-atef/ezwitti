// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get app_name => 'Ezwitti';

  @override
  String get common_ok => 'OK';

  @override
  String get common_yes => 'Yes';

  @override
  String get common_no => 'No';

  @override
  String get common_cancel => 'Cancel';

  @override
  String get common_retry => 'Retry';

  @override
  String get common_loading => 'Loading';

  @override
  String get common_error => 'Error';

  @override
  String get common_noDataAvailable => 'No data available';

  @override
  String get common_somethingWentWrong =>
      'Something went wrong. Please try again.';

  @override
  String get common_noInternet => 'No internet connection';

  @override
  String get common_settings => 'Settings';

  @override
  String get common_done => 'Done';

  @override
  String get error_noInternet => 'No internet connection';

  @override
  String get error_checkInternetTryAgain =>
      'Please check your internet connection and try again.';

  @override
  String get error_nothingToShow =>
      'There is nothing to show right now. Pull to refresh or try again later.';

  @override
  String get error_sessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get error_dataNotFound => 'The requested data was not found.';

  @override
  String get error_conflictRefresh =>
      'This action conflicts with existing data. Please refresh and try again.';

  @override
  String get error_checkInputTryAgain =>
      'Please check your input and try again.';

  @override
  String get error_serverTimeout =>
      'The server took too long to respond. Please try again.';

  @override
  String get error_requestTimeout => 'Request timed out. Please try again.';

  @override
  String get validation_fillAllFields => 'Please fill all fields';

  @override
  String get validation_invalidEmail => 'Please enter a valid email';

  @override
  String get validation_invalidPhone => 'Please enter a valid phone number';

  @override
  String get validation_passwordEmpty => 'Password cannot be empty';

  @override
  String get auth_signIn => 'Sign in';

  @override
  String get auth_signUp => 'Sign up';

  @override
  String get auth_password => 'Password';

  @override
  String get auth_forgotPassword => 'Forgot password?';

  @override
  String get items_title => 'Items';

  @override
  String get items_noItems => 'No items';

  @override
  String get items_itemNotFound => 'Item not found';

  @override
  String get items_itemTitlePrefix => 'Item';

  @override
  String get home_title => 'Home';

  @override
  String get home_openItems => 'Open Items';

  @override
  String get home_widgetsShowcase => 'Widgets Showcase';

  @override
  String get route_missingItemId => 'Missing item id';

  @override
  String get route_notFound => '404 - Page not found';

  @override
  String get foundation_ready => 'App scaffold ready';
}
