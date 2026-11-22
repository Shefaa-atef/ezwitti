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

  @override
  String get welcomeHeading => 'Everyone can invite. Everyone is welcome.';

  @override
  String get welcomeMessage =>
      'Invite someone to a meal, or enjoy an invitation.';

  @override
  String get discoverHeading => 'A meal, closer than you think';

  @override
  String get discoverMessage => 'Discover participating restaurants nearby.';

  @override
  String get simpleHeading => 'A shared meal, made simple';

  @override
  String get simpleMessage =>
      'Choose a restaurant, then sponsor a meal or choose your dish.';

  @override
  String get nextLabel => 'Next';

  @override
  String get startLabel => 'Get started';

  @override
  String get skipLabel => 'Skip';

  @override
  String get chooseRole => 'How would you like to join?';

  @override
  String get roleSponsor => 'Sponsor';

  @override
  String get roleGuest => 'Guest';

  @override
  String get roleRestaurant => 'Restaurant';

  @override
  String get roleSponsorHint => 'Invite someone to a meal.';

  @override
  String get roleGuestHint => 'Choose an available meal.';

  @override
  String get roleRestaurantHint => 'Serve meals through Ezwitti.';

  @override
  String get languageLabel => 'Language';

  @override
  String get demoLabel => 'Demo';

  @override
  String get demoDisclaimer => 'Data, payments and codes are illustrative.';

  @override
  String get helloLabel => 'Welcome';

  @override
  String get chooseRestaurant => 'Choose a restaurant';

  @override
  String get inviteMeal => 'Invite someone to a meal';

  @override
  String get nearbyLabel => 'Nearby restaurants';

  @override
  String get viewAll => 'View all';

  @override
  String get restaurantsLabel => 'Restaurants';

  @override
  String get mapLabel => 'Map';

  @override
  String get listLabel => 'List';

  @override
  String get searchRestaurants => 'Search restaurants or areas';

  @override
  String get availableNow => 'Available now';

  @override
  String get allRestaurants => 'All';

  @override
  String get originalRestaurants => 'Ezwitti restaurants';

  @override
  String get originalBadge => 'Ezwitti';

  @override
  String get openNow => 'Open now';

  @override
  String get closedNow => 'Closed now';

  @override
  String availableCount(String count) {
    return 'Available: $count';
  }

  @override
  String remainingCount(String count) {
    return 'Remaining: $count';
  }

  @override
  String get mealPrice => 'Meal price';

  @override
  String get currencyJod => 'JOD';

  @override
  String get kilometers => 'km';

  @override
  String get uniformPrice =>
      'All meals have the same sponsorship price at this restaurant.';

  @override
  String get menuTitle => 'Meals';

  @override
  String get unavailableMeal => 'Currently unavailable';

  @override
  String get chooseMeal => 'Choose your meal';

  @override
  String get issueCode => 'Get meal code';

  @override
  String get selectedMeal => 'Selected';

  @override
  String get quantityLabel => 'Number of meals';

  @override
  String get totalLabel => 'Total';

  @override
  String get continueLabel => 'Continue';

  @override
  String get payRestaurant => 'Pay the restaurant directly';

  @override
  String get paymentInstructions =>
      'Pay outside the app. The restaurant activates a confirmation code after receiving payment. Scan it to record the sponsorship.';

  @override
  String get paymentReceived => 'I have confirmed receipt of payment';

  @override
  String get activateSponsorCode => 'Activate confirmation code';

  @override
  String get simulatePayment => 'Simulate restaurant confirmation';

  @override
  String get scanSponsorCode => 'Scan restaurant code';

  @override
  String get scanGuestCode => 'Scan guest code';

  @override
  String get confirmSponsorship => 'Confirm sponsorship';

  @override
  String get codeTitle => 'Your meal code';

  @override
  String get codeExpired => 'Code expired';

  @override
  String get renewCode => 'Get a new code';

  @override
  String get showCode => 'Show code';

  @override
  String get expiresLabel => 'Time remaining';

  @override
  String get qrInstructions =>
      'Show this code to restaurant staff to receive your meal.';

  @override
  String get sponsorQrInstructions =>
      'The sponsor scans this code to record meals after payment confirmation.';

  @override
  String get simulateRedemption => 'Simulate meal redemption';

  @override
  String get simulateSponsorScan => 'Simulate sponsor scan';

  @override
  String get successSponsorship => 'Sponsorship recorded';

  @override
  String get successRedemption => 'Enjoy your meal';

  @override
  String get homeLabel => 'Home';

  @override
  String get myInvitations => 'My invitations';

  @override
  String get historyLabel => 'History';

  @override
  String get profileLabel => 'Account';

  @override
  String get settingsLabel => 'Settings';

  @override
  String get changeRole => 'Switch demo role';

  @override
  String get restaurantBalance => 'Available meals';

  @override
  String get restaurantActions => 'Restaurant actions';

  @override
  String get noActiveCode => 'No active code';

  @override
  String get noActiveCodeHint => 'Choose a meal from a restaurant first.';

  @override
  String get viewRestaurants => 'Browse restaurants';

  @override
  String get emptyHistory => 'No activity yet';

  @override
  String get emptyHistoryHint => 'Activity from this demo will appear here.';

  @override
  String get emptyResults => 'No restaurants found';

  @override
  String get clearSearch => 'Clear search and filters';

  @override
  String get backendPending =>
      'This is a UI demo. Accounts and payments are not connected to a live backend yet.';

  @override
  String get guestAllowanceNote => 'Your allowance for the current period.';

  @override
  String get sponsorHistoryLabel => 'Meal sponsorship';

  @override
  String get redemptionHistoryLabel => 'Meal received';

  @override
  String get demoMapCaption => 'Illustrative map of Amman';

  @override
  String get noMeals => 'No meals available';

  @override
  String get errorExpiredCode => 'This code has expired. Get a new one.';

  @override
  String get errorUsedCode => 'This code has already been used.';

  @override
  String get errorInvalidCode => 'This code is not valid for this action.';

  @override
  String get errorWrongRestaurant => 'This code belongs to another restaurant.';

  @override
  String get errorNoInventory => 'This restaurant has no available meals.';

  @override
  String get errorNoAllowance => 'The allowance for this period has been used.';

  @override
  String get errorMealUnavailable =>
      'This dish is no longer available. Choose another.';

  @override
  String get errorPaymentUnconfirmed => 'Confirm receipt of payment first.';

  @override
  String get errorQuantity => 'Choose between 1 and 50 meals.';

  @override
  String get confirmLabel => 'Confirm';

  @override
  String get mealServed => 'Meal served';

  @override
  String get restaurantScanHint =>
      'Create a meal code in the guest demo to try scanning.';

  @override
  String get fixedPriceHint =>
      'One fixed price applies to all restaurant meals.';

  @override
  String get increaseLabel => 'Increase';

  @override
  String get decreaseLabel => 'Decrease';

  @override
  String get scanLabel => 'Scan';

  @override
  String get simulateGuestScan => 'Simulate guest-code scan';
}
