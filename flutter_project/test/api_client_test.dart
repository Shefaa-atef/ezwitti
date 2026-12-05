// AI-assisted change: Checks the live-mode client without a server: token header, JSON bodies, error mapping to FlowFailure/ApiException, offline handling, and the API's JSON shapes for restaurants, codes and history.
import 'dart:convert';

import 'package:ezwitti/features/meal_sponsorships/domain/models/meal_code.dart';
import 'package:ezwitti/features/restaurants/data/restaurant_repository.dart';
import 'package:ezwitti/features/restaurants/domain/models/restaurant.dart';
import 'package:ezwitti/repository/remote/network/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  ApiClient clientFor(
    Future<http.Response> Function(http.Request request) handler, {
    String? token = 'token-1',
  }) => ApiClient(
    baseUrl: 'http://api.test',
    token: () => token,
    httpClient: MockClient(handler),
  );

  http.Response json(Object body, [int status = 200]) => http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  test('sends the access token and JSON body', () async {
    late http.Request seen;
    final api = clientFor((request) async {
      seen = request;
      return json({'ok': true}, 201);
    });
    final result = await api.post('/api/redemptions', {'code': 'K3F9QZ'});
    expect(result, {'ok': true});
    expect(seen.method, 'POST');
    expect(seen.url.toString(), 'http://api.test/api/redemptions');
    expect(seen.headers['authorization'], 'Bearer token-1');
    expect(jsonDecode(seen.body), {'code': 'K3F9QZ'});
  });

  test('omits the header when signed out, and accepts empty replies', () async {
    final api = clientFor((request) async {
      expect(request.headers.containsKey('authorization'), isFalse);
      return http.Response('', 204);
    }, token: null);
    expect(await api.delete('/api/me'), isNull);
  });

  test('business rules become FlowFailure with the same name', () async {
    for (final error in FlowError.values) {
      final api = clientFor((_) async => json({'error': error.name}, 409));
      await expectLater(
        api.post('/api/redemptions', {'code': 'K3F9QZ'}),
        throwsA(isA<FlowFailure>().having((f) => f.error, 'error', error)),
      );
    }
  });

  test('other errors become ApiException with code and status', () async {
    final api = clientFor(
      (_) async => json({
        'error': 'notConfigured',
        'missing': ['SUPABASE_URL'],
      }, 503),
    );
    await expectLater(
      api.get('/api/restaurants'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.code, 'code', 'notConfigured')
            .having((e) => e.status, 'status', 503),
      ),
    );
    final broken = clientFor((_) async => http.Response('<html>', 500));
    await expectLater(
      broken.get('/api/me'),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', 'serverError')),
    );
  });

  test('network failures are reported as offline', () async {
    final api = clientFor((_) async => throw http.ClientException('down'));
    await expectLater(
      api.get('/api/me'),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', 'offline')),
    );
  });

  test('reads restaurants, codes and history in the API shape', () {
    final repository = ApiRestaurantRepository()
      ..replace([
        {
          'id': 1,
          'nameAr': 'دار عزوتي',
          'nameEn': 'Dar Ezwitti',
          'areaAr': 'جبل اللويبدة',
          'areaEn': 'Jabal Al Lweibdeh',
          'price': 2,
          'image': 'assets/images/restaurant-ezwitti-wasat-albalad.png',
          'latitude': 31.959,
          'longitude': 35.9262,
          'original': true,
          'open': true,
          'available': 18,
          'meals': [
            {
              'id': 'chicken',
              'nameAr': 'دجاج',
              'nameEn': 'Chicken and rice',
              'image': 'chicken-rice.png',
              'available': true,
            },
          ],
        },
      ]);
    final restaurant = repository.find(1);
    expect(restaurant.image, 'assets/images/restaurant-ezwitti-wasat-albalad.png');
    expect(restaurant.meals.single.id, 'chicken');
    expect(restaurant.price, 2.0);
    expect(restaurant.currency, Currency.jod);
    expect(restaurant.distanceKmFrom(31.958, 35.905), greaterThan(0));
    expect(repository.initialInventory, {1: 18});
    expect(assetForImageKey(null), 'assets/images/jordanian-table.png');

    final code = MealCode.fromJson({
      'id': '6f1c7b2a-0000-4000-8000-000000000001',
      'shortCode': 'K3F9QZ',
      'qrPayload': 'ezwitti:K3F9QZ',
      'purpose': 'redemption',
      'restaurantId': 1,
      'mealId': 'chicken',
      'quantity': 1,
      'expiresAt': '2026-11-27T12:05:00Z',
      'usedAt': null,
    });
    expect(code.purpose, CodePurpose.redemption);
    expect(code.payload, 'ezwitti:K3F9QZ');

    final event = MealEvent.fromJson({
      'id': 7,
      'purpose': 'sponsorship',
      'restaurantId': 1,
      'mealId': null,
      'quantity': 6,
      'date': '2026-11-27T12:00:00Z',
    });
    expect(event.purpose, CodePurpose.sponsorship);
    expect(event.quantity, 6);
  });
}
