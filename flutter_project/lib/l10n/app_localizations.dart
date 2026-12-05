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

  /// No description provided for @currencyOmr.
  ///
  /// In en, this message translates to:
  /// **'OMR'**
  String get currencyOmr;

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
  /// **'Payment happens at the restaurant, outside the app.'**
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
  /// **'Restaurant confirmation'**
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
  /// **'Confirm pickup'**
  String get simulateRedemption;

  /// No description provided for @simulateSponsorScan.
  ///
  /// In en, this message translates to:
  /// **'Sponsor has scanned the code'**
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
  /// **'Account type'**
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
  /// **'Your activity will appear here.'**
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
  /// **'Hold the guest\'s code inside the frame.'**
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
  /// **'Scan guest code'**
  String get simulateGuestScan;

  /// No description provided for @showAllOnMap.
  ///
  /// In en, this message translates to:
  /// **'Show all restaurants'**
  String get showAllOnMap;

  /// No description provided for @mapOffline.
  ///
  /// In en, this message translates to:
  /// **'The map needs an internet connection. The list still works.'**
  String get mapOffline;

  /// No description provided for @mealsLeftLabel.
  ///
  /// In en, this message translates to:
  /// **'meals left this period'**
  String get mealsLeftLabel;

  /// No description provided for @restaurantsCount.
  ///
  /// In en, this message translates to:
  /// **'Participating restaurants · {count}'**
  String restaurantsCount(String count);

  /// No description provided for @statInvited.
  ///
  /// In en, this message translates to:
  /// **'Meals you gave'**
  String get statInvited;

  /// No description provided for @statAvailable.
  ///
  /// In en, this message translates to:
  /// **'Meals ready now'**
  String get statAvailable;

  /// No description provided for @statRestaurants.
  ///
  /// In en, this message translates to:
  /// **'Restaurants'**
  String get statRestaurants;

  /// No description provided for @statReceived.
  ///
  /// In en, this message translates to:
  /// **'Meals received'**
  String get statReceived;

  /// No description provided for @statServed.
  ///
  /// In en, this message translates to:
  /// **'Meals served'**
  String get statServed;

  /// No description provided for @todayMeals.
  ///
  /// In en, this message translates to:
  /// **'On the table today'**
  String get todayMeals;

  /// No description provided for @locationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationLabel;

  /// No description provided for @recentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get recentActivity;

  /// No description provided for @memberSince.
  ///
  /// In en, this message translates to:
  /// **'Ezwitti member'**
  String get memberSince;

  /// No description provided for @onboardSponsorTitle.
  ///
  /// In en, this message translates to:
  /// **'Your invitation reaches someone who needs it'**
  String get onboardSponsorTitle;

  /// No description provided for @onboardSponsorMessage.
  ///
  /// In en, this message translates to:
  /// **'Choose a restaurant and how many meals, then pay the restaurant directly.'**
  String get onboardSponsorMessage;

  /// No description provided for @onboardRestaurantTitle.
  ///
  /// In en, this message translates to:
  /// **'Your kitchen, at the heart of it'**
  String get onboardRestaurantTitle;

  /// No description provided for @onboardRestaurantMessage.
  ///
  /// In en, this message translates to:
  /// **'Receive sponsored meals and serve each one with a single scan.'**
  String get onboardRestaurantMessage;

  /// No description provided for @accountSection.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountSection;

  /// No description provided for @personalInfo.
  ///
  /// In en, this message translates to:
  /// **'Personal information'**
  String get personalInfo;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumber;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailAddress;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @changesSaved.
  ///
  /// In en, this message translates to:
  /// **'Changes saved'**
  String get changesSaved;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get nameRequired;

  /// No description provided for @addYourName.
  ///
  /// In en, this message translates to:
  /// **'Add your name'**
  String get addYourName;

  /// No description provided for @optionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optionalLabel;

  /// No description provided for @notificationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsLabel;

  /// No description provided for @notifyCodes.
  ///
  /// In en, this message translates to:
  /// **'Meal code reminders'**
  String get notifyCodes;

  /// No description provided for @notifyCodesHint.
  ///
  /// In en, this message translates to:
  /// **'A reminder before a code expires.'**
  String get notifyCodesHint;

  /// No description provided for @notifyActivity.
  ///
  /// In en, this message translates to:
  /// **'Sponsorship and pickup updates'**
  String get notifyActivity;

  /// No description provided for @notifyActivityHint.
  ///
  /// In en, this message translates to:
  /// **'When a meal is confirmed or collected.'**
  String get notifyActivityHint;

  /// No description provided for @notifyNearby.
  ///
  /// In en, this message translates to:
  /// **'New restaurants nearby'**
  String get notifyNearby;

  /// No description provided for @notifyNearbyHint.
  ///
  /// In en, this message translates to:
  /// **'When a restaurant joins near you.'**
  String get notifyNearbyHint;

  /// No description provided for @privacyLabel.
  ///
  /// In en, this message translates to:
  /// **'Privacy and data'**
  String get privacyLabel;

  /// No description provided for @anonymousGiving.
  ///
  /// In en, this message translates to:
  /// **'Give anonymously'**
  String get anonymousGiving;

  /// No description provided for @anonymousGivingHint.
  ///
  /// In en, this message translates to:
  /// **'Restaurants and guests never see your name.'**
  String get anonymousGivingHint;

  /// No description provided for @shareFirstName.
  ///
  /// In en, this message translates to:
  /// **'Share my first name with the restaurant'**
  String get shareFirstName;

  /// No description provided for @shareFirstNameHint.
  ///
  /// In en, this message translates to:
  /// **'Only when you collect a meal.'**
  String get shareFirstNameHint;

  /// No description provided for @clearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear activity history'**
  String get clearHistory;

  /// No description provided for @clearHistoryHint.
  ///
  /// In en, this message translates to:
  /// **'Removes past activity from this device.'**
  String get clearHistoryHint;

  /// No description provided for @historyCleared.
  ///
  /// In en, this message translates to:
  /// **'Activity history cleared'**
  String get historyCleared;

  /// No description provided for @dangerZone.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get dangerZone;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountHint.
  ///
  /// In en, this message translates to:
  /// **'Permanently removes your profile, settings and activity.'**
  String get deleteAccountHint;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Your name, contact details, settings and activity will be removed from this device, and any active code will stop working. This cannot be undone.'**
  String get deleteAccountBody;

  /// No description provided for @deleteConfirmPrompt.
  ///
  /// In en, this message translates to:
  /// **'Type {word} to confirm'**
  String deleteConfirmPrompt(String word);

  /// No description provided for @deleteConfirmWord.
  ///
  /// In en, this message translates to:
  /// **'DELETE'**
  String get deleteConfirmWord;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account was deleted'**
  String get accountDeleted;

  /// No description provided for @supportLabel.
  ///
  /// In en, this message translates to:
  /// **'Help and support'**
  String get supportLabel;

  /// No description provided for @helpFaq.
  ///
  /// In en, this message translates to:
  /// **'Help and FAQ'**
  String get helpFaq;

  /// No description provided for @termsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get termsOfUse;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'About Ezwitti'**
  String get aboutApp;

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'Ezwitti helps neighbours share meals with dignity. Sponsors pay participating restaurants directly, and guests choose a dish and collect it with a short-lived code.'**
  String get aboutBody;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String versionLabel(String version);

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @logOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out of Ezwitti?'**
  String get logOutTitle;

  /// No description provided for @logOutBody.
  ///
  /// In en, this message translates to:
  /// **'Your current session will end. Your profile and settings stay on this device.'**
  String get logOutBody;

  /// No description provided for @faq1Q.
  ///
  /// In en, this message translates to:
  /// **'What is Ezwitti?'**
  String get faq1Q;

  /// No description provided for @faq1A.
  ///
  /// In en, this message translates to:
  /// **'Ezwitti connects people who want to treat someone to a meal with people who would welcome one, through participating restaurants.'**
  String get faq1A;

  /// No description provided for @faq2Q.
  ///
  /// In en, this message translates to:
  /// **'How does a sponsor pay?'**
  String get faq2Q;

  /// No description provided for @faq2A.
  ///
  /// In en, this message translates to:
  /// **'The sponsor pays the restaurant directly. The restaurant confirms the payment, and the sponsor scans or types the confirmation code to record the meals.'**
  String get faq2A;

  /// No description provided for @faq3Q.
  ///
  /// In en, this message translates to:
  /// **'How do I collect a meal?'**
  String get faq3Q;

  /// No description provided for @faq3A.
  ///
  /// In en, this message translates to:
  /// **'Choose a restaurant and a dish, then show your code. Staff scan it, or type the six characters printed under the QR code.'**
  String get faq3A;

  /// No description provided for @faq4Q.
  ///
  /// In en, this message translates to:
  /// **'Why did my code expire?'**
  String get faq4Q;

  /// No description provided for @faq4A.
  ///
  /// In en, this message translates to:
  /// **'Codes last five minutes so they cannot be shared or reused. You can get a new one at any time.'**
  String get faq4A;

  /// No description provided for @faq5Q.
  ///
  /// In en, this message translates to:
  /// **'Who can see my name?'**
  String get faq5Q;

  /// No description provided for @faq5A.
  ///
  /// In en, this message translates to:
  /// **'Nobody by default. In Privacy and data you choose whether a restaurant sees your first name when you collect a meal.'**
  String get faq5A;

  /// No description provided for @termsBody.
  ///
  /// In en, this message translates to:
  /// **'Using Ezwitti\n\nEzwitti connects sponsors, guests and participating restaurants. Restaurants prepare and serve every meal and are responsible for its quality.\n\nPayments\n\nSponsors pay restaurants directly, outside the app. A sponsorship is recorded only after the restaurant confirms the payment.\n\nCodes\n\nEach code is personal, works once and expires after five minutes. Do not share or copy codes.\n\nFair use\n\nGuests use their allowance for their own meals. Accounts that misuse codes or allowances may be closed.'**
  String get termsBody;

  /// No description provided for @privacyBody.
  ///
  /// In en, this message translates to:
  /// **'What we keep\n\nYour name, phone number, email, notification choices and privacy choices are stored on this device. Your activity history stays on this device too.\n\nWhat restaurants see\n\nRestaurants see a meal code, the dish and the quantity. They see your first name only if you allow it. Sponsors who give anonymously are never named.\n\nYour control\n\nYou can edit your details, clear your activity history or delete your account at any time from Privacy and data.'**
  String get privacyBody;

  /// No description provided for @enterCodeManually.
  ///
  /// In en, this message translates to:
  /// **'Enter code instead'**
  String get enterCodeManually;

  /// No description provided for @enterCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the code'**
  String get enterCodeTitle;

  /// No description provided for @enterCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Type the six characters printed under the QR code.'**
  String get enterCodeHint;

  /// No description provided for @codeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get codeLabel;

  /// No description provided for @submitCode.
  ///
  /// In en, this message translates to:
  /// **'Confirm code'**
  String get submitCode;

  /// No description provided for @orLabel.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get orLabel;

  /// No description provided for @signUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your {role} account'**
  String signUpTitle(String role);

  /// No description provided for @signUpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'It takes less than a minute.'**
  String get signUpSubtitle;

  /// No description provided for @logInTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get logInTitle;

  /// No description provided for @logInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to continue as {role}.'**
  String logInSubtitle(String role);

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters'**
  String get passwordTooShort;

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

  /// No description provided for @agreePrefix.
  ///
  /// In en, this message translates to:
  /// **'I agree to the'**
  String get agreePrefix;

  /// No description provided for @andLabel.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get andLabel;

  /// No description provided for @termsRequired.
  ///
  /// In en, this message translates to:
  /// **'Accept the terms to continue'**
  String get termsRequired;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get haveAccount;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'New to Ezwitti?'**
  String get noAccount;

  /// No description provided for @payStep1.
  ///
  /// In en, this message translates to:
  /// **'Pay the total to the restaurant cashier.'**
  String get payStep1;

  /// No description provided for @payStep2.
  ///
  /// In en, this message translates to:
  /// **'Staff confirm the payment and show you a code.'**
  String get payStep2;

  /// No description provided for @payStep3.
  ///
  /// In en, this message translates to:
  /// **'Scan or type that code to record your meals.'**
  String get payStep3;

  /// No description provided for @sponsorScanHint.
  ///
  /// In en, this message translates to:
  /// **'Hold the code the restaurant shows you inside the frame.'**
  String get sponsorScanHint;

  /// No description provided for @allowanceOf.
  ///
  /// In en, this message translates to:
  /// **'{left} of {total}'**
  String allowanceOf(String left, String total);

  /// No description provided for @errorNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'The service is not set up yet. Try again later.'**
  String get errorNotConfigured;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Email or password is incorrect.'**
  String get errorInvalidCredentials;

  /// No description provided for @errorEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists. Log in instead.'**
  String get errorEmailInUse;

  /// No description provided for @errorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Choose a stronger password.'**
  String get errorWeakPassword;

  /// No description provided for @errorConfirmEmail.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email from the message we sent, then log in.'**
  String get errorConfirmEmail;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a moment and try again.'**
  String get errorTooManyRequests;

  /// No description provided for @waitingForScan.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the code to be scanned…'**
  String get waitingForScan;

  /// No description provided for @resetEmailSent.
  ///
  /// In en, this message translates to:
  /// **'If this email has an account, a reset link is on its way.'**
  String get resetEmailSent;

  /// No description provided for @manageMenu.
  ///
  /// In en, this message translates to:
  /// **'Manage menus'**
  String get manageMenu;

  /// No description provided for @manageMenuHint.
  ///
  /// In en, this message translates to:
  /// **'Menus and meals'**
  String get manageMenuHint;

  /// No description provided for @menusTitle.
  ///
  /// In en, this message translates to:
  /// **'Menus'**
  String get menusTitle;

  /// No description provided for @newMenu.
  ///
  /// In en, this message translates to:
  /// **'New menu'**
  String get newMenu;

  /// No description provided for @editMenu.
  ///
  /// In en, this message translates to:
  /// **'Edit menu'**
  String get editMenu;

  /// No description provided for @noMenusTitle.
  ///
  /// In en, this message translates to:
  /// **'No menus yet'**
  String get noMenusTitle;

  /// No description provided for @noMenusBody.
  ///
  /// In en, this message translates to:
  /// **'Create a menu, then add your meals to it.'**
  String get noMenusBody;

  /// No description provided for @menuActive.
  ///
  /// In en, this message translates to:
  /// **'Shown'**
  String get menuActive;

  /// No description provided for @menuInactive.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get menuInactive;

  /// No description provided for @allMeals.
  ///
  /// In en, this message translates to:
  /// **'All meals'**
  String get allMeals;

  /// No description provided for @allMealsHint.
  ///
  /// In en, this message translates to:
  /// **'Add, edit or pause your meals'**
  String get allMealsHint;

  /// No description provided for @nameArLabel.
  ///
  /// In en, this message translates to:
  /// **'Name in Arabic'**
  String get nameArLabel;

  /// No description provided for @nameEnLabel.
  ///
  /// In en, this message translates to:
  /// **'Name in English'**
  String get nameEnLabel;

  /// No description provided for @descriptionArLabel.
  ///
  /// In en, this message translates to:
  /// **'Description in Arabic'**
  String get descriptionArLabel;

  /// No description provided for @descriptionEnLabel.
  ///
  /// In en, this message translates to:
  /// **'Description in English'**
  String get descriptionEnLabel;

  /// No description provided for @fieldOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get fieldOptional;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get fieldRequired;

  /// No description provided for @menuActiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Show this menu'**
  String get menuActiveLabel;

  /// No description provided for @menuActiveHint.
  ///
  /// In en, this message translates to:
  /// **'Turn off to hide the menu without deleting it.'**
  String get menuActiveHint;

  /// No description provided for @saveLabel.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveLabel;

  /// No description provided for @deleteLabel.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteLabel;

  /// No description provided for @deleteMenu.
  ///
  /// In en, this message translates to:
  /// **'Delete menu'**
  String get deleteMenu;

  /// No description provided for @deleteMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this menu?'**
  String get deleteMenuTitle;

  /// No description provided for @deleteMenuBody.
  ///
  /// In en, this message translates to:
  /// **'Only the menu is removed. Its meals stay in your meal list.'**
  String get deleteMenuBody;

  /// No description provided for @menuMeals.
  ///
  /// In en, this message translates to:
  /// **'Meals on this menu'**
  String get menuMeals;

  /// No description provided for @addMealToMenu.
  ///
  /// In en, this message translates to:
  /// **'Add meal'**
  String get addMealToMenu;

  /// No description provided for @noMenuMealsTitle.
  ///
  /// In en, this message translates to:
  /// **'This menu is empty'**
  String get noMenuMealsTitle;

  /// No description provided for @noMenuMealsBody.
  ///
  /// In en, this message translates to:
  /// **'Add meals from your meal list.'**
  String get noMenuMealsBody;

  /// No description provided for @removeFromMenu.
  ///
  /// In en, this message translates to:
  /// **'Remove from menu'**
  String get removeFromMenu;

  /// No description provided for @pickMealTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a meal'**
  String get pickMealTitle;

  /// No description provided for @allMealsOnMenu.
  ///
  /// In en, this message translates to:
  /// **'Every meal is already on this menu.'**
  String get allMealsOnMenu;

  /// No description provided for @createMealInstead.
  ///
  /// In en, this message translates to:
  /// **'Create a new meal'**
  String get createMealInstead;

  /// No description provided for @mealsTitle.
  ///
  /// In en, this message translates to:
  /// **'Meals'**
  String get mealsTitle;

  /// No description provided for @newMeal.
  ///
  /// In en, this message translates to:
  /// **'New meal'**
  String get newMeal;

  /// No description provided for @editMeal.
  ///
  /// In en, this message translates to:
  /// **'Edit meal'**
  String get editMeal;

  /// No description provided for @noMealsTitle.
  ///
  /// In en, this message translates to:
  /// **'No meals yet'**
  String get noMealsTitle;

  /// No description provided for @noMealsBody.
  ///
  /// In en, this message translates to:
  /// **'Create your first meal.'**
  String get noMealsBody;

  /// No description provided for @mealsListLiveNote.
  ///
  /// In en, this message translates to:
  /// **'Shows the meals on your menus and the meals you added in this session.'**
  String get mealsListLiveNote;

  /// No description provided for @slugLabel.
  ///
  /// In en, this message translates to:
  /// **'Short code'**
  String get slugLabel;

  /// No description provided for @slugHint.
  ///
  /// In en, this message translates to:
  /// **'Lower-case English letters, numbers and dashes, like falafel-wrap'**
  String get slugHint;

  /// No description provided for @slugInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use lower-case English letters, numbers and dashes only.'**
  String get slugInvalid;

  /// No description provided for @mealPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get mealPhoto;

  /// No description provided for @mealAvailableLabel.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get mealAvailableLabel;

  /// No description provided for @mealAvailableHint.
  ///
  /// In en, this message translates to:
  /// **'Turn off when the meal runs out. Guests cannot choose it.'**
  String get mealAvailableHint;

  /// No description provided for @mealUnavailableTag.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get mealUnavailableTag;

  /// No description provided for @deleteMeal.
  ///
  /// In en, this message translates to:
  /// **'Delete meal'**
  String get deleteMeal;

  /// No description provided for @deleteMealTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this meal?'**
  String get deleteMealTitle;

  /// No description provided for @deleteMealBody.
  ///
  /// In en, this message translates to:
  /// **'It is removed from every menu. Meals with sponsorships or meal codes cannot be deleted.'**
  String get deleteMealBody;

  /// No description provided for @errorMealHasActivity.
  ///
  /// In en, this message translates to:
  /// **'This meal has sponsorships or meal codes, so it cannot be changed or deleted.'**
  String get errorMealHasActivity;

  /// No description provided for @errorAlreadyOnMenu.
  ///
  /// In en, this message translates to:
  /// **'This meal is already on the menu.'**
  String get errorAlreadyOnMenu;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'Only this restaurant\'s account can do this.'**
  String get errorForbidden;

  /// No description provided for @restaurantNotLinkedTitle.
  ///
  /// In en, this message translates to:
  /// **'Restaurant not linked'**
  String get restaurantNotLinkedTitle;

  /// No description provided for @restaurantNotLinkedHint.
  ///
  /// In en, this message translates to:
  /// **'Your account isn\'t linked to a restaurant yet. Restaurant onboarding is coming soon.'**
  String get restaurantNotLinkedHint;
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
