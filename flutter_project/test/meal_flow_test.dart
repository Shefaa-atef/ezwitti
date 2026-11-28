// AI-assisted change: Verifies the transaction rules, typed short codes, sign-out and immutable balances under failure, expiry and replay.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ezwitti/features/auth/domain/models/app_role.dart';
import 'package:ezwitti/features/meal_sponsorships/domain/models/meal_code.dart';
import 'package:ezwitti/features/meal_sponsorships/providers/meal_flow_providers.dart';
import 'package:ezwitti/features/meal_sponsorships/vm/meal_flow_vm.dart';
import 'package:ezwitti/features/restaurants/data/demo_restaurant_repository.dart';
import 'package:ezwitti/features/restaurants/domain/models/restaurant.dart';

void main() {
  late ProviderContainer container;
  late MealFlowVm vm;
  late DateTime now;
  setUp(() {
    now = DateTime.utc(2026, 11, 22, 12);
    container = ProviderContainer(
      overrides: [
        restaurantRepositoryProvider.overrideWithValue(
          DemoRestaurantRepository(),
        ),
        mealClockProvider.overrideWithValue(() => now),
      ],
    );
    vm = container.read(mealFlowProvider.notifier);
  });
  tearDown(() => container.dispose());
  Matcher failure(FlowError error) =>
      isA<FlowFailure>().having((e) => e.error, 'error', error);

  test(
    'payment must be confirmed and credited only after the sponsor scan',
    () {
      expect(
        () => vm.activateSponsorship(1, 5, paymentReceived: false),
        throwsA(failure(FlowError.paymentUnconfirmed)),
      );
      expect(container.read(mealFlowProvider).inventory[1], 18);
      final code = vm.activateSponsorship(1, 5, paymentReceived: true);
      expect(container.read(mealFlowProvider).inventory[1], 18);
      final event = vm.completeSponsorship(code.id, 1);
      expect(event.quantity, 5);
      expect(container.read(mealFlowProvider).inventory[1], 23);
      expect(
        () => vm.completeSponsorship(code.id, 1),
        throwsA(failure(FlowError.used)),
      );
      expect(container.read(mealFlowProvider).inventory[1], 23);
      expect(container.read(mealFlowProvider).history, hasLength(1));
    },
  );

  test(
    'one successful guest redemption consumes one meal and one allowance',
    () {
      final before = container.read(mealFlowProvider);
      final code = vm.issueGuestCode(1, 'falafel');
      expect(code.payload, startsWith('ezwitti-demo:redemption:'));
      expect(container.read(mealFlowProvider).inventory[1], 18);
      vm.redeemGuest(code.id, 1);
      final after = container.read(mealFlowProvider);
      expect(after.inventory[1], 17);
      expect(after.allowance, 1);
      expect(after.guestCode, isNull);
      expect(before.inventory[1], 18);
      expect(
        () => vm.redeemGuest(code.id, 1),
        throwsA(failure(FlowError.used)),
      );
      expect(container.read(mealFlowProvider).history, hasLength(1));
    },
  );

  test('expired codes do not consume balances and may be replaced', () {
    final code = vm.issueGuestCode(1, 'hummus');
    now = code.expiresAt;
    expect(
      () => vm.redeemGuest(code.id, 1),
      throwsA(failure(FlowError.expired)),
    );
    expect(container.read(mealFlowProvider).inventory[1], 18);
    expect(container.read(mealFlowProvider).allowance, 2);
    final renewed = vm.issueGuestCode(1, 'hummus');
    expect(renewed.id, isNot(code.id));
    expect(
      () => vm.redeemGuest(code.id, 1),
      throwsA(failure(FlowError.invalid)),
    );
    vm.redeemGuest(renewed.id, 1);
    expect(container.read(mealFlowProvider).inventory[1], 17);
  });

  test('wrong restaurant and wrong purpose cannot redeem a meal', () {
    final guest = vm.issueGuestCode(1, 'falafel');
    final sponsor = vm.activateSponsorship(1, 3, paymentReceived: true);
    expect(
      () => vm.redeemGuest(guest.id, 2),
      throwsA(failure(FlowError.wrongRestaurant)),
    );
    expect(
      () => vm.redeemGuest(sponsor.id, 1),
      throwsA(failure(FlowError.invalid)),
    );
    expect(
      () => vm.completeSponsorship(guest.id, 1),
      throwsA(failure(FlowError.invalid)),
    );
    expect(container.read(mealFlowProvider).inventory[1], 18);
    expect(container.read(mealFlowProvider).history, isEmpty);
  });

  test('allowance cannot be exhausted twice or become negative', () {
    for (var i = 0; i < 2; i++) {
      final code = vm.issueGuestCode(1, 'falafel');
      vm.redeemGuest(code.id, 1);
    }
    expect(
      () => vm.issueGuestCode(1, 'falafel'),
      throwsA(failure(FlowError.noAllowance)),
    );
    expect(container.read(mealFlowProvider).allowance, 0);
    expect(container.read(mealFlowProvider).inventory[1], 16);
  });

  test(
    'unavailable meals, closed restaurants and invalid quantities are rejected',
    () {
      // The real branches are all open with full menus, so this rule check
      // adds a closed branch and a dish that is off today.
      const offToday = Meal(
        id: 'falafel-off',
        nameAr: 'فلافل',
        nameEn: 'Falafel',
        descriptionAr: '',
        descriptionEn: '',
        image: 'assets/images/falafel.png',
        available: false,
      );
      final downtown = DemoRestaurantRepository.branches.first;
      final fixture = ProviderContainer(
        overrides: [
          restaurantRepositoryProvider.overrideWithValue(
            DemoRestaurantRepository(
              initialInventory: const {1: 18, 9: 5},
              restaurants: [
                Restaurant(
                  id: 1,
                  nameAr: downtown.nameAr,
                  nameEn: downtown.nameEn,
                  areaAr: downtown.areaAr,
                  areaEn: downtown.areaEn,
                  price: downtown.price,
                  image: downtown.image,
                  latitude: downtown.latitude,
                  longitude: downtown.longitude,
                  meals: [...downtown.meals, offToday],
                ),
                Restaurant(
                  id: 9,
                  nameAr: 'مغلق',
                  nameEn: 'Closed',
                  areaAr: '',
                  areaEn: '',
                  price: 1,
                  image: downtown.image,
                  latitude: downtown.latitude,
                  longitude: downtown.longitude,
                  meals: downtown.meals,
                  open: false,
                ),
              ],
            ),
          ),
        ],
      );
      addTearDown(fixture.dispose);
      final vm = fixture.read(mealFlowProvider.notifier);
      expect(
        () => vm.issueGuestCode(1, 'falafel-off'),
        throwsA(failure(FlowError.mealUnavailable)),
      );
      expect(
        () => vm.issueGuestCode(9, 'falafel'),
        throwsA(failure(FlowError.closed)),
      );
      for (final quantity in [0, 51]) {
        expect(
          () => vm.activateSponsorship(1, quantity, paymentReceived: true),
          throwsA(failure(FlowError.invalidQuantity)),
        );
      }
      expect(fixture.read(mealFlowProvider).history, isEmpty);
    },
  );

  test('the real branches carry their own currency and distance', () {
    final repository = DemoRestaurantRepository();
    final downtown = repository.find(1);
    final samail = repository.find(2);
    expect(downtown.currency, Currency.jod);
    expect(downtown.price, 1);
    expect(samail.currency, Currency.omr);
    expect(samail.price, 1.5);
    expect(DemoRestaurantRepository.distanceFromOrigin(downtown), lessThan(5));
    expect(
      DemoRestaurantRepository.distanceFromOrigin(samail),
      inInclusiveRange(2200, 2500),
    );
  });

  test('empty inventory cannot issue a code', () {
    final empty = ProviderContainer(
      overrides: [
        restaurantRepositoryProvider.overrideWithValue(
          DemoRestaurantRepository(initialInventory: {1: 0, 2: 7}),
        ),
      ],
    );
    addTearDown(empty.dispose);
    expect(
      () => empty.read(mealFlowProvider.notifier).issueGuestCode(1, 'falafel'),
      throwsA(failure(FlowError.noInventory)),
    );
    expect(empty.read(mealFlowProvider).inventory[1], 0);
  });

  test('a typed short code redeems exactly like a scan', () {
    final code = vm.issueGuestCode(1, 'falafel');
    expect(code.shortCode, hasLength(6));
    expect(code.shortCode.split('').every(shortCodeAlphabet.contains), isTrue);
    final spaced =
        '${code.shortCode.substring(0, 3).toLowerCase()} ${code.shortCode.substring(3)}';
    final event = vm.redeemGuestByShortCode(spaced, 1);
    expect(event.mealId, 'falafel');
    expect(container.read(mealFlowProvider).inventory[1], 17);
    expect(
      () => vm.redeemGuestByShortCode(code.shortCode, 1),
      throwsA(failure(FlowError.used)),
    );
  });

  test(
    'typed codes reject unknown, wrong-restaurant and wrong-purpose codes',
    () {
      final guest = vm.issueGuestCode(1, 'falafel');
      expect(
        () => vm.redeemGuestByShortCode('ZZZZZZ', 1),
        throwsA(failure(FlowError.invalid)),
      );
      expect(
        () => vm.redeemGuestByShortCode(guest.shortCode, 2),
        throwsA(failure(FlowError.wrongRestaurant)),
      );
      expect(
        () => vm.completeSponsorshipByShortCode(guest.shortCode, 1),
        throwsA(failure(FlowError.invalid)),
      );
      final sponsor = vm.activateSponsorship(1, 3, paymentReceived: true);
      expect(sponsor.shortCode, isNot(guest.shortCode));
      vm.completeSponsorshipByShortCode(sponsor.shortCode, 1);
      expect(container.read(mealFlowProvider).inventory[1], 21);
    },
  );

  test('typed codes expire with the code', () {
    final code = vm.issueGuestCode(1, 'falafel');
    now = now.add(const Duration(minutes: 5));
    expect(
      () => vm.redeemGuestByShortCode(code.shortCode, 1),
      throwsA(failure(FlowError.expired)),
    );
  });

  test('sign-out and clearing history reset the session', () {
    vm.chooseRole(AppRole.guest);
    vm.redeemGuest(vm.issueGuestCode(1, 'falafel').id, 1);
    vm.clearHistory();
    expect(container.read(mealFlowProvider).history, isEmpty);
    expect(container.read(mealFlowProvider).allowance, 1);
    vm.signOut();
    final state = container.read(mealFlowProvider);
    expect(state.role, isNull);
    expect(state.allowance, 2);
    expect(state.inventory[1], 18);
    expect(state.guestCode, isNull);
  });
}
