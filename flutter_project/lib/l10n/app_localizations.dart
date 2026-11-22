import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @app_name.
  ///
  /// In en, this message translates to:
  /// **'Ezwitti'**
  String get app_name;

  /// No description provided for @common_ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get common_ok;

  /// No description provided for @common_yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get common_yes;

  /// No description provided for @common_no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get common_no;

  /// No description provided for @common_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get common_cancel;

  /// No description provided for @common_retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get common_retry;

  /// No description provided for @common_loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get common_loading;

  /// No description provided for @common_error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get common_error;

  /// No description provided for @common_noDataAvailable.
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get common_noDataAvailable;

  /// No description provided for @common_somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get common_somethingWentWrong;

  /// No description provided for @common_noInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get common_noInternet;

  /// No description provided for @common_settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get common_settings;

  /// No description provided for @common_done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get common_done;

  /// No description provided for @error_noInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get error_noInternet;

  /// No description provided for @error_checkInternetTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Please check your internet connection and try again.'**
  String get error_checkInternetTryAgain;

  /// No description provided for @error_nothingToShow.
  ///
  /// In en, this message translates to:
  /// **'There is nothing to show right now. Pull to refresh or try again later.'**
  String get error_nothingToShow;

  /// No description provided for @error_sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get error_sessionExpired;

  /// No description provided for @error_dataNotFound.
  ///
  /// In en, this message translates to:
  /// **'The requested data was not found.'**
  String get error_dataNotFound;

  /// No description provided for @error_conflictRefresh.
  ///
  /// In en, this message translates to:
  /// **'This action conflicts with existing data. Please refresh and try again.'**
  String get error_conflictRefresh;

  /// No description provided for @error_checkInputTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Please check your input and try again.'**
  String get error_checkInputTryAgain;

  /// No description provided for @error_serverTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server took too long to respond. Please try again.'**
  String get error_serverTimeout;

  /// No description provided for @error_requestTimeout.
  ///
  /// In en, this message translates to:
  /// **'Request timed out. Please try again.'**
  String get error_requestTimeout;

  /// No description provided for @validation_fillAllFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill all fields'**
  String get validation_fillAllFields;

  /// No description provided for @validation_invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get validation_invalidEmail;

  /// No description provided for @validation_invalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid phone number'**
  String get validation_invalidPhone;

  /// No description provided for @validation_passwordEmpty.
  ///
  /// In en, this message translates to:
  /// **'Password cannot be empty'**
  String get validation_passwordEmpty;

  /// No description provided for @auth_signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get auth_signIn;

  /// No description provided for @auth_signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get auth_signUp;

  /// No description provided for @auth_password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get auth_password;

  /// No description provided for @auth_forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get auth_forgotPassword;

  /// No description provided for @items_title.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get items_title;

  /// No description provided for @items_noItems.
  ///
  /// In en, this message translates to:
  /// **'No items'**
  String get items_noItems;

  /// No description provided for @items_itemNotFound.
  ///
  /// In en, this message translates to:
  /// **'Item not found'**
  String get items_itemNotFound;

  /// No description provided for @items_itemTitlePrefix.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get items_itemTitlePrefix;

  /// No description provided for @home_title.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home_title;

  /// No description provided for @home_openItems.
  ///
  /// In en, this message translates to:
  /// **'Open Items'**
  String get home_openItems;

  /// No description provided for @home_widgetsShowcase.
  ///
  /// In en, this message translates to:
  /// **'Widgets Showcase'**
  String get home_widgetsShowcase;

  /// No description provided for @route_missingItemId.
  ///
  /// In en, this message translates to:
  /// **'Missing item id'**
  String get route_missingItemId;

  /// No description provided for @route_notFound.
  ///
  /// In en, this message translates to:
  /// **'404 - Page not found'**
  String get route_notFound;

  /// No description provided for @foundation_ready.
  ///
  /// In en, this message translates to:
  /// **'App scaffold ready'**
  String get foundation_ready;

  /// No description provided for @welcomeHeading.
  ///
  /// In en, this message translates to:
  /// **'Everyone can invite. Everyone is welcome.'**
  String get welcomeHeading;

  /// No description provided for @welcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Invite someone to a meal, or enjoy an invitation.'**
  String get welcomeMessage;

  /// No description provided for @discoverHeading.
  ///
  /// In en, this message translates to:
  /// **'A meal, closer than you think'**
  String get discoverHeading;

  /// No description provided for @discoverMessage.
  ///
  /// In en, this message translates to:
  /// **'Discover participating restaurants nearby.'**
  String get discoverMessage;

  /// No description provided for @simpleHeading.
  ///
  /// In en, this message translates to:
  /// **'A shared meal, made simple'**
  String get simpleHeading;

  /// No description provided for @simpleMessage.
  ///
  /// In en, this message translates to:
  /// **'Choose a restaurant, then sponsor a meal or choose your dish.'**
  String get simpleMessage;

  /// No description provided for @nextLabel.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextLabel;

  /// No description provided for @startLabel.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get startLabel;

  /// No description provided for @skipLabel.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skipLabel;

  /// No description provided for @chooseRole.
  ///
  /// In en, this message translates to:
  /// **'How would you like to join?'**
  String get chooseRole;

  /// No description provided for @roleSponsor.
  ///
  /// In en, this message translates to:
  /// **'Sponsor'**
  String get roleSponsor;

  /// No description provided for @roleGuest.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get roleGuest;

  /// No description provided for @roleRestaurant.
  ///
  /// In en, this message translates to:
  /// **'Restaurant'**
  String get roleRestaurant;

  /// No description provided for @roleSponsorHint.
  ///
  /// In en, this message translates to:
  /// **'Invite someone to a meal.'**
  String get roleSponsorHint;

  /// No description provided for @roleGuestHint.
  ///
  /// In en, this message translates to:
  /// **'Choose an available meal.'**
  String get roleGuestHint;

  /// No description provided for @roleRestaurantHint.
  ///
  /// In en, this message translates to:
  /// **'Serve meals through Ezwitti.'**
  String get roleRestaurantHint;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @demoLabel.
  ///
  /// In en, this message translates to:
  /// **'Demo'**
  String get demoLabel;

  /// No description provided for @demoDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Data, payments and codes are illustrative.'**
  String get demoDisclaimer;

  /// No description provided for @helloLabel.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get helloLabel;

  /// No description provided for @chooseRestaurant.
  ///
  /// In en, this message translates to:
  /// **'Choose a restaurant'**
  String get chooseRestaurant;

  /// No description provided for @inviteMeal.
  ///
  /// In en, this message translates to:
  /// **'Invite someone to a meal'**
  String get inviteMeal;

  /// No description provided for @nearbyLabel.
  ///
  /// In en, this message translates to:
  /// **'Nearby restaurants'**
  String get nearbyLabel;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @restaurantsLabel.
  ///
  /// In en, this message translates to:
  /// **'Restaurants'**
  String get restaurantsLabel;

  /// No description provided for @mapLabel.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get mapLabel;

  /// No description provided for @listLabel.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get listLabel;

  /// No description provided for @searchRestaurants.
  ///
  /// In en, this message translates to:
  /// **'Search restaurants or areas'**
  String get searchRestaurants;

  /// No description provided for @availableNow.
  ///
  /// In en, this message translates to:
  /// **'Available now'**
  String get availableNow;

  /// No description provided for @allRestaurants.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allRestaurants;

  /// No description provided for @originalRestaurants.
  ///
  /// In en, this message translates to:
  /// **'Ezwitti restaurants'**
  String get originalRestaurants;

  /// No description provided for @originalBadge.
  ///
  /// In en, this message translates to:
  /// **'Ezwitti'**
  String get originalBadge;

  /// No description provided for @openNow.
  ///
  /// In en, this message translates to:
  /// **'Open now'**
  String get openNow;

  /// No description provided for @closedNow.
  ///
  /// In en, this message translates to:
  /// **'Closed now'**
  String get closedNow;

  /// No description provided for @availableCount.
  ///
  /// In en, this message translates to:
  /// **'Available: {count}'**
  String availableCount(String count);

  /// No description provided for @remainingCount.
  ///
  /// In en, this message translates to:
  /// **'Remaining: {count}'**
  String remainingCount(String count);

  /// No description provided for @mealPrice.
  ///
  /// In en, this message translates to:
  /// **'Meal price'**
  String get mealPrice;

  /// No description provided for @currencyJod.
  ///
  /// In en, this message translates to:
  /// **'JOD'**
  String get currencyJod;

  /// No description provided for @kilometers.
  ///
  /// In en, this message translates to:
  /// **'km'**
  String get kilometers;

  /// No description provided for @uniformPrice.
  ///
  /// In en, this message translates to:
  /// **'All meals have the same sponsorship price at this restaurant.'**
  String get uniformPrice;

  /// No description provided for @menuTitle.
  ///
  /// In en, this message translates to:
  /// **'Meals'**
  String get menuTitle;

  /// No description provided for @unavailableMeal.
  ///
  /// In en, this message translates to:
  /// **'Currently unavailable'**
  String get unavailableMeal;

  /// No description provided for @chooseMeal.
  ///
  /// In en, this message translates to:
  /// **'Choose your meal'**
  String get chooseMeal;

  /// No description provided for @issueCode.
  ///
  /// In en, this message translates to:
  /// **'Get meal code'**
  String get issueCode;

  /// No description provided for @selectedMeal.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selectedMeal;

  /// No description provided for @quantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Number of meals'**
  String get quantityLabel;

  /// No description provided for @totalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get totalLabel;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @payRestaurant.
  ///
  /// In en, this message translates to:
  /// **'Pay the restaurant directly'**
  String get payRestaurant;

  /// No description provided for @paymentInstructions.
  ///
  /// In en, this message translates to:
  /// **'Pay outside the app. The restaurant activates a confirmation code after receiving payment. Scan it to record the sponsorship.'**
  String get paymentInstructions;

  /// No description provided for @paymentReceived.
  ///
  /// In en, this message translates to:
  /// **'I have confirmed receipt of payment'**
  String get paymentReceived;

  /// No description provided for @activateSponsorCode.
  ///
  /// In en, this message translates to:
  /// **'Activate confirmation code'**
  String get activateSponsorCode;

  /// No description provided for @simulatePayment.
  ///
  /// In en, this message translates to:
  /// **'Simulate restaurant confirmation'**
  String get simulatePayment;

  /// No description provided for @scanSponsorCode.
  ///
  /// In en, this message translates to:
  /// **'Scan restaurant code'**
  String get scanSponsorCode;

  /// No description provided for @scanGuestCode.
  ///
  /// In en, this message translates to:
  /// **'Scan guest code'**
  String get scanGuestCode;

  /// No description provided for @confirmSponsorship.
  ///
  /// In en, this message translates to:
  /// **'Confirm sponsorship'**
  String get confirmSponsorship;

  /// No description provided for @codeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your meal code'**
  String get codeTitle;

  /// No description provided for @codeExpired.
  ///
  /// In en, this message translates to:
  /// **'Code expired'**
  String get codeExpired;

  /// No description provided for @renewCode.
  ///
  /// In en, this message translates to:
  /// **'Get a new code'**
  String get renewCode;

  /// No description provided for @showCode.
  ///
  /// In en, this message translates to:
  /// **'Show code'**
  String get showCode;

  /// No description provided for @expiresLabel.
  ///
  /// In en, this message translates to:
  /// **'Time remaining'**
  String get expiresLabel;

  /// No description provided for @qrInstructions.
  ///
  /// In en, this message translates to:
  /// **'Show this code to restaurant staff to receive your meal.'**
  String get qrInstructions;

  /// No description provided for @sponsorQrInstructions.
  ///
  /// In en, this message translates to:
  /// **'The sponsor scans this code to record meals after payment confirmation.'**
  String get sponsorQrInstructions;

  /// No description provided for @simulateRedemption.
  ///
  /// In en, this message translates to:
  /// **'Simulate meal redemption'**
  String get simulateRedemption;

  /// No description provided for @simulateSponsorScan.
  ///
  /// In en, this message translates to:
  /// **'Simulate sponsor scan'**
  String get simulateSponsorScan;

  /// No description provided for @successSponsorship.
  ///
  /// In en, this message translates to:
  /// **'Sponsorship recorded'**
  String get successSponsorship;

  /// No description provided for @successRedemption.
  ///
  /// In en, this message translates to:
  /// **'Enjoy your meal'**
  String get successRedemption;

  /// No description provided for @homeLabel.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeLabel;

  /// No description provided for @myInvitations.
  ///
  /// In en, this message translates to:
  /// **'My invitations'**
  String get myInvitations;

  /// No description provided for @historyLabel.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyLabel;

  /// No description provided for @profileLabel.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profileLabel;

  /// No description provided for @settingsLabel.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsLabel;

  /// No description provided for @changeRole.
  ///
  /// In en, this message translates to:
  /// **'Switch demo role'**
  String get changeRole;

  /// No description provided for @restaurantBalance.
  ///
  /// In en, this message translates to:
  /// **'Available meals'**
  String get restaurantBalance;

  /// No description provided for @restaurantActions.
  ///
  /// In en, this message translates to:
  /// **'Restaurant actions'**
  String get restaurantActions;

  /// No description provided for @noActiveCode.
  ///
  /// In en, this message translates to:
  /// **'No active code'**
  String get noActiveCode;

  /// No description provided for @noActiveCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a meal from a restaurant first.'**
  String get noActiveCodeHint;

  /// No description provided for @viewRestaurants.
  ///
  /// In en, this message translates to:
  /// **'Browse restaurants'**
  String get viewRestaurants;

  /// No description provided for @emptyHistory.
  ///
  /// In en, this message translates to:
  /// **'No activity yet'**
  String get emptyHistory;

  /// No description provided for @emptyHistoryHint.
  ///
  /// In en, this message translates to:
  /// **'Activity from this demo will appear here.'**
  String get emptyHistoryHint;

  /// No description provided for @emptyResults.
  ///
  /// In en, this message translates to:
  /// **'No restaurants found'**
  String get emptyResults;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search and filters'**
  String get clearSearch;

  /// No description provided for @backendPending.
  ///
  /// In en, this message translates to:
  /// **'This is a UI demo. Accounts and payments are not connected to a live backend yet.'**
  String get backendPending;

  /// No description provided for @guestAllowanceNote.
  ///
  /// In en, this message translates to:
  /// **'Your allowance for the current period.'**
  String get guestAllowanceNote;

  /// No description provided for @sponsorHistoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Meal sponsorship'**
  String get sponsorHistoryLabel;

  /// No description provided for @redemptionHistoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Meal received'**
  String get redemptionHistoryLabel;

  /// No description provided for @demoMapCaption.
  ///
  /// In en, this message translates to:
  /// **'Illustrative map of Amman'**
  String get demoMapCaption;

  /// No description provided for @noMeals.
  ///
  /// In en, this message translates to:
  /// **'No meals available'**
  String get noMeals;

  /// No description provided for @errorExpiredCode.
  ///
  /// In en, this message translates to:
  /// **'This code has expired. Get a new one.'**
  String get errorExpiredCode;

  /// No description provided for @errorUsedCode.
  ///
  /// In en, this message translates to:
  /// **'This code has already been used.'**
  String get errorUsedCode;

  /// No description provided for @errorInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'This code is not valid for this action.'**
  String get errorInvalidCode;

  /// No description provided for @errorWrongRestaurant.
  ///
  /// In en, this message translates to:
  /// **'This code belongs to another restaurant.'**
  String get errorWrongRestaurant;

  /// No description provided for @errorNoInventory.
  ///
  /// In en, this message translates to:
  /// **'This restaurant has no available meals.'**
  String get errorNoInventory;

  /// No description provided for @errorNoAllowance.
  ///
  /// In en, this message translates to:
  /// **'The allowance for this period has been used.'**
  String get errorNoAllowance;

  /// No description provided for @errorMealUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This dish is no longer available. Choose another.'**
  String get errorMealUnavailable;

  /// No description provided for @errorPaymentUnconfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirm receipt of payment first.'**
  String get errorPaymentUnconfirmed;

  /// No description provided for @errorQuantity.
  ///
  /// In en, this message translates to:
  /// **'Choose between 1 and 50 meals.'**
  String get errorQuantity;

  /// No description provided for @confirmLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmLabel;

  /// No description provided for @mealServed.
  ///
  /// In en, this message translates to:
  /// **'Meal served'**
  String get mealServed;

  /// No description provided for @restaurantScanHint.
  ///
  /// In en, this message translates to:
  /// **'Create a meal code in the guest demo to try scanning.'**
  String get restaurantScanHint;

  /// No description provided for @fixedPriceHint.
  ///
  /// In en, this message translates to:
  /// **'One fixed price applies to all restaurant meals.'**
  String get fixedPriceHint;

  /// No description provided for @increaseLabel.
  ///
  /// In en, this message translates to:
  /// **'Increase'**
  String get increaseLabel;

  /// No description provided for @decreaseLabel.
  ///
  /// In en, this message translates to:
  /// **'Decrease'**
  String get decreaseLabel;

  /// No description provided for @scanLabel.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get scanLabel;

  /// No description provided for @simulateGuestScan.
  ///
  /// In en, this message translates to:
  /// **'Simulate guest-code scan'**
  String get simulateGuestScan;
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
      <String>['ar', 'en'].contains(locale.languageCode);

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
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
