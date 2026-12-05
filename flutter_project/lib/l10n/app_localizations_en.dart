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
  String get currencyOmr => 'OMR';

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
      'Payment happens at the restaurant, outside the app.';

  @override
  String get paymentReceived => 'I have confirmed receipt of payment';

  @override
  String get activateSponsorCode => 'Activate confirmation code';

  @override
  String get simulatePayment => 'Restaurant confirmation';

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
  String get simulateRedemption => 'Confirm pickup';

  @override
  String get simulateSponsorScan => 'Sponsor has scanned the code';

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
  String get changeRole => 'Account type';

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
  String get emptyHistoryHint => 'Your activity will appear here.';

  @override
  String get emptyResults => 'No restaurants found';

  @override
  String get clearSearch => 'Clear search and filters';

  @override
  String get guestAllowanceNote => 'Your allowance for the current period.';

  @override
  String get sponsorHistoryLabel => 'Meal sponsorship';

  @override
  String get redemptionHistoryLabel => 'Meal received';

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
  String get restaurantScanHint => 'Hold the guest\'s code inside the frame.';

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
  String get simulateGuestScan => 'Scan guest code';

  @override
  String get showAllOnMap => 'Show all restaurants';

  @override
  String get mapOffline =>
      'The map needs an internet connection. The list still works.';

  @override
  String get mealsLeftLabel => 'meals left this period';

  @override
  String restaurantsCount(String count) {
    return 'Participating restaurants · $count';
  }

  @override
  String get statInvited => 'Meals you gave';

  @override
  String get statAvailable => 'Meals ready now';

  @override
  String get statRestaurants => 'Restaurants';

  @override
  String get statReceived => 'Meals received';

  @override
  String get statServed => 'Meals served';

  @override
  String get todayMeals => 'On the table today';

  @override
  String get locationLabel => 'Location';

  @override
  String get recentActivity => 'Recent activity';

  @override
  String get memberSince => 'Ezwitti member';

  @override
  String get onboardSponsorTitle =>
      'Your invitation reaches someone who needs it';

  @override
  String get onboardSponsorMessage =>
      'Choose a restaurant and how many meals, then pay the restaurant directly.';

  @override
  String get onboardRestaurantTitle => 'Your kitchen, at the heart of it';

  @override
  String get onboardRestaurantMessage =>
      'Receive sponsored meals and serve each one with a single scan.';

  @override
  String get accountSection => 'Account';

  @override
  String get personalInfo => 'Personal information';

  @override
  String get fullName => 'Full name';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get emailAddress => 'Email';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get changesSaved => 'Changes saved';

  @override
  String get nameRequired => 'Enter your name';

  @override
  String get addYourName => 'Add your name';

  @override
  String get optionalLabel => 'Optional';

  @override
  String get notificationsLabel => 'Notifications';

  @override
  String get notifyCodes => 'Meal code reminders';

  @override
  String get notifyCodesHint => 'A reminder before a code expires.';

  @override
  String get notifyActivity => 'Sponsorship and pickup updates';

  @override
  String get notifyActivityHint => 'When a meal is confirmed or collected.';

  @override
  String get notifyNearby => 'New restaurants nearby';

  @override
  String get notifyNearbyHint => 'When a restaurant joins near you.';

  @override
  String get privacyLabel => 'Privacy and data';

  @override
  String get anonymousGiving => 'Give anonymously';

  @override
  String get anonymousGivingHint =>
      'Restaurants and guests never see your name.';

  @override
  String get shareFirstName => 'Share my first name with the restaurant';

  @override
  String get shareFirstNameHint => 'Only when you collect a meal.';

  @override
  String get clearHistory => 'Clear activity history';

  @override
  String get clearHistoryHint => 'Removes past activity from this device.';

  @override
  String get historyCleared => 'Activity history cleared';

  @override
  String get dangerZone => 'Delete account';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountHint =>
      'Permanently removes your profile, settings and activity.';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountBody =>
      'Your name, contact details, settings and activity will be removed from this device, and any active code will stop working. This cannot be undone.';

  @override
  String deleteConfirmPrompt(String word) {
    return 'Type $word to confirm';
  }

  @override
  String get deleteConfirmWord => 'DELETE';

  @override
  String get accountDeleted => 'Your account was deleted';

  @override
  String get supportLabel => 'Help and support';

  @override
  String get helpFaq => 'Help and FAQ';

  @override
  String get termsOfUse => 'Terms of use';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get aboutApp => 'About Ezwitti';

  @override
  String get aboutBody =>
      'Ezwitti helps neighbours share meals with dignity. Sponsors pay participating restaurants directly, and guests choose a dish and collect it with a short-lived code.';

  @override
  String versionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get logOut => 'Log out';

  @override
  String get logOutTitle => 'Log out of Ezwitti?';

  @override
  String get logOutBody =>
      'Your current session will end. Your profile and settings stay on this device.';

  @override
  String get faq1Q => 'What is Ezwitti?';

  @override
  String get faq1A =>
      'Ezwitti connects people who want to treat someone to a meal with people who would welcome one, through participating restaurants.';

  @override
  String get faq2Q => 'How does a sponsor pay?';

  @override
  String get faq2A =>
      'The sponsor pays the restaurant directly. The restaurant confirms the payment, and the sponsor scans or types the confirmation code to record the meals.';

  @override
  String get faq3Q => 'How do I collect a meal?';

  @override
  String get faq3A =>
      'Choose a restaurant and a dish, then show your code. Staff scan it, or type the six characters printed under the QR code.';

  @override
  String get faq4Q => 'Why did my code expire?';

  @override
  String get faq4A =>
      'Codes last five minutes so they cannot be shared or reused. You can get a new one at any time.';

  @override
  String get faq5Q => 'Who can see my name?';

  @override
  String get faq5A =>
      'Nobody by default. In Privacy and data you choose whether a restaurant sees your first name when you collect a meal.';

  @override
  String get termsBody =>
      'Using Ezwitti\n\nEzwitti connects sponsors, guests and participating restaurants. Restaurants prepare and serve every meal and are responsible for its quality.\n\nPayments\n\nSponsors pay restaurants directly, outside the app. A sponsorship is recorded only after the restaurant confirms the payment.\n\nCodes\n\nEach code is personal, works once and expires after five minutes. Do not share or copy codes.\n\nFair use\n\nGuests use their allowance for their own meals. Accounts that misuse codes or allowances may be closed.';

  @override
  String get privacyBody =>
      'What we keep\n\nYour name, phone number, email, notification choices and privacy choices are stored on this device. Your activity history stays on this device too.\n\nWhat restaurants see\n\nRestaurants see a meal code, the dish and the quantity. They see your first name only if you allow it. Sponsors who give anonymously are never named.\n\nYour control\n\nYou can edit your details, clear your activity history or delete your account at any time from Privacy and data.';

  @override
  String get enterCodeManually => 'Enter code instead';

  @override
  String get enterCodeTitle => 'Enter the code';

  @override
  String get enterCodeHint =>
      'Type the six characters printed under the QR code.';

  @override
  String get codeLabel => 'Code';

  @override
  String get submitCode => 'Confirm code';

  @override
  String get orLabel => 'or';

  @override
  String signUpTitle(String role) {
    return 'Create your $role account';
  }

  @override
  String get signUpSubtitle => 'It takes less than a minute.';

  @override
  String get logInTitle => 'Welcome back';

  @override
  String logInSubtitle(String role) {
    return 'Log in to continue as $role.';
  }

  @override
  String get passwordTooShort => 'Use at least 8 characters';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get agreePrefix => 'I agree to the';

  @override
  String get andLabel => 'and';

  @override
  String get termsRequired => 'Accept the terms to continue';

  @override
  String get haveAccount => 'Already have an account?';

  @override
  String get noAccount => 'New to Ezwitti?';

  @override
  String get payStep1 => 'Pay the total to the restaurant cashier.';

  @override
  String get payStep2 => 'Staff confirm the payment and show you a code.';

  @override
  String get payStep3 => 'Scan or type that code to record your meals.';

  @override
  String get sponsorScanHint =>
      'Hold the code the restaurant shows you inside the frame.';

  @override
  String allowanceOf(String left, String total) {
    return '$left of $total';
  }

  @override
  String get errorNotConfigured =>
      'The service is not set up yet. Try again later.';

  @override
  String get errorInvalidCredentials => 'Email or password is incorrect.';

  @override
  String get errorEmailInUse =>
      'An account with this email already exists. Log in instead.';

  @override
  String get errorWeakPassword => 'Choose a stronger password.';

  @override
  String get errorConfirmEmail =>
      'Confirm your email from the message we sent, then log in.';

  @override
  String get errorTooManyRequests =>
      'Too many attempts. Wait a moment and try again.';

  @override
  String get waitingForScan => 'Waiting for the code to be scanned…';

  @override
  String get resetEmailSent =>
      'If this email has an account, a reset link is on its way.';

  @override
  String get manageMenu => 'Manage menus';

  @override
  String get manageMenuHint => 'Menus and meals';

  @override
  String get menusTitle => 'Menus';

  @override
  String get newMenu => 'New menu';

  @override
  String get editMenu => 'Edit menu';

  @override
  String get noMenusTitle => 'No menus yet';

  @override
  String get noMenusBody => 'Create a menu, then add your meals to it.';

  @override
  String get menuActive => 'Shown';

  @override
  String get menuInactive => 'Hidden';

  @override
  String get allMeals => 'All meals';

  @override
  String get allMealsHint => 'Add, edit or pause your meals';

  @override
  String get nameArLabel => 'Name in Arabic';

  @override
  String get nameEnLabel => 'Name in English';

  @override
  String get descriptionArLabel => 'Description in Arabic';

  @override
  String get descriptionEnLabel => 'Description in English';

  @override
  String get fieldOptional => 'Optional';

  @override
  String get fieldRequired => 'Required';

  @override
  String get menuActiveLabel => 'Show this menu';

  @override
  String get menuActiveHint => 'Turn off to hide the menu without deleting it.';

  @override
  String get saveLabel => 'Save';

  @override
  String get deleteLabel => 'Delete';

  @override
  String get deleteMenu => 'Delete menu';

  @override
  String get deleteMenuTitle => 'Delete this menu?';

  @override
  String get deleteMenuBody =>
      'Only the menu is removed. Its meals stay in your meal list.';

  @override
  String get menuMeals => 'Meals on this menu';

  @override
  String get addMealToMenu => 'Add meal';

  @override
  String get noMenuMealsTitle => 'This menu is empty';

  @override
  String get noMenuMealsBody => 'Add meals from your meal list.';

  @override
  String get removeFromMenu => 'Remove from menu';

  @override
  String get pickMealTitle => 'Choose a meal';

  @override
  String get allMealsOnMenu => 'Every meal is already on this menu.';

  @override
  String get createMealInstead => 'Create a new meal';

  @override
  String get mealsTitle => 'Meals';

  @override
  String get newMeal => 'New meal';

  @override
  String get editMeal => 'Edit meal';

  @override
  String get noMealsTitle => 'No meals yet';

  @override
  String get noMealsBody => 'Create your first meal.';

  @override
  String get mealsListLiveNote =>
      'Shows the meals on your menus and the meals you added in this session.';

  @override
  String get slugLabel => 'Short code';

  @override
  String get slugHint =>
      'Lower-case English letters, numbers and dashes, like falafel-wrap';

  @override
  String get slugInvalid =>
      'Use lower-case English letters, numbers and dashes only.';

  @override
  String get mealPhoto => 'Photo';

  @override
  String get mealAvailableLabel => 'Available';

  @override
  String get mealAvailableHint =>
      'Turn off when the meal runs out. Guests cannot choose it.';

  @override
  String get mealUnavailableTag => 'Not available';

  @override
  String get deleteMeal => 'Delete meal';

  @override
  String get deleteMealTitle => 'Delete this meal?';

  @override
  String get deleteMealBody =>
      'It is removed from every menu. Meals with sponsorships or meal codes cannot be deleted.';

  @override
  String get errorMealHasActivity =>
      'This meal has sponsorships or meal codes, so it cannot be changed or deleted.';

  @override
  String get errorAlreadyOnMenu => 'This meal is already on the menu.';

  @override
  String get errorForbidden => 'Only this restaurant\'s account can do this.';

  @override
  String get restaurantNotLinkedTitle => 'Restaurant not linked';

  @override
  String get restaurantNotLinkedHint =>
      'Your account isn\'t linked to a restaurant yet. Restaurant onboarding is coming soon.';
}
