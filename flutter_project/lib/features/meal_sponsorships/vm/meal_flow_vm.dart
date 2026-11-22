// AI-assisted change: Implements inspectable local-only inventory, allowance and one-use QR rules, ready for later server integration.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/domain/models/app_role.dart';
import '../../restaurants/domain/models/restaurant.dart';
import '../domain/models/meal_code.dart';
import '../providers/meal_flow_providers.dart';

class MealFlowState {
  const MealFlowState({
    required this.inventory,
    this.role,
    this.allowance = 2,
    this.guestCode,
    this.sponsorCode,
    this.history = const [],
  });
  final Map<int, int> inventory;
  final AppRole? role;
  final int allowance;
  final MealCode? guestCode, sponsorCode;
  final List<MealEvent> history;
  MealFlowState copyWith({
    Map<int, int>? inventory,
    AppRole? role,
    int? allowance,
    MealCode? guestCode,
    MealCode? sponsorCode,
    bool clearGuest = false,
    bool clearSponsor = false,
    List<MealEvent>? history,
  }) => MealFlowState(
    inventory: Map.unmodifiable(inventory ?? this.inventory),
    role: role ?? this.role,
    allowance: allowance ?? this.allowance,
    guestCode: clearGuest ? null : guestCode ?? this.guestCode,
    sponsorCode: clearSponsor ? null : sponsorCode ?? this.sponsorCode,
    history: List.unmodifiable(history ?? this.history),
  );
}

class MealFlowVm extends Notifier<MealFlowState> {
  final _usedCodes = <String>{};
  var _serial = 0;
  @override
  MealFlowState build() {
    final repository = ref.watch(restaurantRepositoryProvider);
    return MealFlowState(
      inventory: Map.unmodifiable(repository.initialInventory),
      allowance: repository.initialAllowance,
    );
  }

  DateTime get now => ref.read(mealClockProvider)();
  Restaurant restaurant(int id) =>
      ref.read(restaurantRepositoryProvider).find(id);
  void chooseRole(AppRole role) => state = state.copyWith(role: role);

  int secondsLeft(MealCode code) =>
      code.expiresAt.difference(now).inSeconds.clamp(0, 300);

  MealCode _newCode(
    CodePurpose purpose,
    int id, {
    String? mealId,
    int quantity = 1,
  }) => MealCode(
    id: '${now.microsecondsSinceEpoch}-${++_serial}',
    purpose: purpose,
    restaurantId: id,
    expiresAt: now.add(const Duration(minutes: 5)),
    mealId: mealId,
    quantity: quantity,
  );

  MealCode issueGuestCode(int restaurantId, String mealId) {
    final r = restaurant(restaurantId);
    if (!r.open) throw const FlowFailure(FlowError.closed);
    if (state.allowance <= 0) throw const FlowFailure(FlowError.noAllowance);
    if ((state.inventory[restaurantId] ?? 0) <= 0) {
      throw const FlowFailure(FlowError.noInventory);
    }
    if (!r.meals.any((m) => m.id == mealId && m.available)) {
      throw const FlowFailure(FlowError.mealUnavailable);
    }
    final code = _newCode(CodePurpose.redemption, restaurantId, mealId: mealId);
    state = state.copyWith(guestCode: code);
    return code;
  }

  MealCode activateSponsorship(
    int restaurantId,
    int quantity, {
    required bool paymentReceived,
  }) {
    if (!paymentReceived) throw const FlowFailure(FlowError.paymentUnconfirmed);
    if (quantity < 1 || quantity > 50) {
      throw const FlowFailure(FlowError.invalidQuantity);
    }
    if (!restaurant(restaurantId).open) {
      throw const FlowFailure(FlowError.closed);
    }
    final code = _newCode(
      CodePurpose.sponsorship,
      restaurantId,
      quantity: quantity,
    );
    state = state.copyWith(sponsorCode: code);
    return code;
  }

  void _validate(
    String id,
    int restaurantId,
    MealCode? code,
    CodePurpose purpose,
  ) {
    if (_usedCodes.contains(id)) throw const FlowFailure(FlowError.used);
    if (code == null || code.id != id || code.purpose != purpose) {
      throw const FlowFailure(FlowError.invalid);
    }
    if (code.restaurantId != restaurantId) {
      throw const FlowFailure(FlowError.wrongRestaurant);
    }
    if (!now.isBefore(code.expiresAt)) {
      throw const FlowFailure(FlowError.expired);
    }
    if (!restaurant(restaurantId).open) {
      throw const FlowFailure(FlowError.closed);
    }
  }

  MealEvent redeemGuest(String id, int restaurantId) {
    _validate(id, restaurantId, state.guestCode, CodePurpose.redemption);
    final code = state.guestCode!;
    if (state.allowance <= 0) throw const FlowFailure(FlowError.noAllowance);
    if ((state.inventory[restaurantId] ?? 0) <= 0) {
      throw const FlowFailure(FlowError.noInventory);
    }
    if (!restaurant(
      restaurantId,
    ).meals.any((m) => m.id == code.mealId && m.available)) {
      throw const FlowFailure(FlowError.mealUnavailable);
    }
    final event = MealEvent(
      purpose: CodePurpose.redemption,
      restaurantId: restaurantId,
      quantity: 1,
      mealId: code.mealId,
      date: now,
    );
    _usedCodes.add(id);
    // One state assignment keeps all local demo balances consistent.
    state = state.copyWith(
      inventory: {
        ...state.inventory,
        restaurantId: state.inventory[restaurantId]! - 1,
      },
      allowance: state.allowance - 1,
      clearGuest: true,
      history: [event, ...state.history],
    );
    return event;
  }

  MealEvent completeSponsorship(String id, int restaurantId) {
    _validate(id, restaurantId, state.sponsorCode, CodePurpose.sponsorship);
    final code = state.sponsorCode!;
    final event = MealEvent(
      purpose: CodePurpose.sponsorship,
      restaurantId: restaurantId,
      quantity: code.quantity,
      date: now,
    );
    _usedCodes.add(id);
    state = state.copyWith(
      inventory: {
        ...state.inventory,
        restaurantId: state.inventory[restaurantId]! + code.quantity,
      },
      clearSponsor: true,
      history: [event, ...state.history],
    );
    return event;
  }
}
