// AI-assisted change: Local inventory, allowance and one-use code rules for on-device mode, plus applyServer for live mode where the API is the authority.
import 'dart:math';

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

/// Alphabet for typeable codes: no 0/O or 1/I, so codes survive being read
/// aloud or copied by hand.
const shortCodeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

/// Upper-cases a typed code and drops spaces, dashes and a leading '#'.
String normalizeShortCode(String input) =>
    input.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

class MealFlowVm extends Notifier<MealFlowState> {
  final _usedCodes = <String>{};
  final _usedShortCodes = <String>{};
  final _random = Random.secure();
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

  /// Ends the session: role, codes, history and balances return to their
  /// starting values. Used by log out and account deletion.
  void signOut() {
    final repository = ref.read(restaurantRepositoryProvider);
    _usedCodes.clear();
    _usedShortCodes.clear();
    state = MealFlowState(
      inventory: Map.unmodifiable(repository.initialInventory),
      allowance: repository.initialAllowance,
    );
  }

  /// Removes past activity without touching balances or active codes.
  void clearHistory() => state = state.copyWith(history: const []);

  /// Live mode: replaces balances, codes and history with what the server
  /// reports. The server is the authority; local rules are not applied.
  void applyServer({
    AppRole? role,
    Map<int, int>? inventory,
    int? allowance,
    List<MealEvent>? history,
    MealCode? guestCode,
    bool clearGuest = false,
    MealCode? sponsorCode,
    bool clearSponsor = false,
  }) => state = state.copyWith(
    role: role,
    inventory: inventory,
    allowance: allowance,
    history: history,
    guestCode: guestCode,
    clearGuest: clearGuest,
    sponsorCode: sponsorCode,
    clearSponsor: clearSponsor,
  );

  String _newShortCode() {
    String code;
    do {
      code = String.fromCharCodes([
        for (var i = 0; i < 6; i++)
          shortCodeAlphabet.codeUnitAt(
            _random.nextInt(shortCodeAlphabet.length),
          ),
      ]);
    } while (_usedShortCodes.contains(code) ||
        code == state.guestCode?.shortCode ||
        code == state.sponsorCode?.shortCode);
    return code;
  }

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
    shortCode: _newShortCode(),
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
    _usedShortCodes.add(code.shortCode);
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
    _usedShortCodes.add(code.shortCode);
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

  /// Resolves a typed short code to the active code of [purpose], applying
  /// the same rules as a scan.
  String _idForShortCode(String input, CodePurpose purpose) {
    final entered = normalizeShortCode(input);
    if (_usedShortCodes.contains(entered)) {
      throw const FlowFailure(FlowError.used);
    }
    final code = purpose == CodePurpose.redemption
        ? state.guestCode
        : state.sponsorCode;
    if (code == null || code.shortCode != entered) {
      throw const FlowFailure(FlowError.invalid);
    }
    return code.id;
  }

  /// Restaurant staff typing the guest's code instead of scanning it.
  MealEvent redeemGuestByShortCode(String input, int restaurantId) =>
      redeemGuest(_idForShortCode(input, CodePurpose.redemption), restaurantId);

  /// The sponsor typing the restaurant's confirmation code.
  MealEvent completeSponsorshipByShortCode(String input, int restaurantId) =>
      completeSponsorship(
        _idForShortCode(input, CodePurpose.sponsorship),
        restaurantId,
      );
}
