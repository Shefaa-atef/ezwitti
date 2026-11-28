// AI-assisted change: Tests the hackathon assistant: on-device answers in Arabic and English, live restaurant listing, the Gemini client's history, fallback and busy handling, and the chat screen end to end.
// The hackathon code lives outside lib/ on purpose (the real app must not
// include it), so it is imported by relative path.
// ignore_for_file: avoid_relative_lib_imports
import 'dart:convert';

import 'package:ezwitti/core/theme/app_theme.dart';
import 'package:ezwitti/features/meal_sponsorships/providers/meal_flow_providers.dart';
import 'package:ezwitti/features/restaurants/data/demo_restaurant_repository.dart';
import 'package:ezwitti/l10n/app_localizations.dart';
import 'package:ezwitti/repository/remote/network/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../hackathon/lib/features/ai_assistant/data/assistant_repository.dart';
import '../hackathon/lib/features/ai_assistant/domain/models/chat_message.dart';
import '../hackathon/lib/features/ai_assistant/presentation/assistant_page.dart';
import '../hackathon/lib/features/ai_assistant/presentation/assistant_strings.dart';
import '../hackathon/lib/features/ai_assistant/providers/assistant_providers.dart';

void main() {
  final repository = DemoRestaurantRepository();

  AssistantKnowledge knowledge(String language) => AssistantKnowledge(
    l10n: lookupAppLocalizations(Locale(language)),
    strings: language == 'ar' ? AssistantStrings.ar : AssistantStrings.en,
    language: language,
    restaurants: repository.restaurants,
    inventory: repository.initialInventory,
  );

  Future<String> ask(String question, String language) =>
      const OnDeviceAssistant().reply([
        ChatMessage(role: ChatRole.user, text: question),
      ], knowledge(language));

  test('on-device answers pick the matching FAQ in both languages', () async {
    final ar = lookupAppLocalizations(const Locale('ar'));
    final en = lookupAppLocalizations(const Locale('en'));
    expect(await ask('كيف أستلم وجبتي؟', 'ar'), ar.faq3A);
    expect(await ask('How does a sponsor pay?', 'en'), en.faq2A);
    expect(await ask('Why did my code expire?', 'en'), en.faq4A);
    expect(await ask('من يرى اسمي؟', 'ar'), ar.faq5A);
    expect(
      await ask('كيف أحذف حسابي؟', 'ar'),
      AssistantStrings.ar.deleteAnswer,
    );
    expect(
      await ask('What is the weather?', 'en'),
      AssistantStrings.en.fallback,
    );
  });

  test('"meals now" lists open restaurants with stock, most first', () async {
    final answer = await ask('أي المطاعم فيها وجبات الآن؟', 'ar');
    final lines = answer.split('\n');
    expect(lines.first, AssistantStrings.ar.restaurantsNowIntro);
    expect(lines[1], contains('دار عزوتي'));
    expect(lines[1], contains('18'));
    expect(answer, isNot(contains('سفرة عمّان')), reason: 'closed, no stock');
  });

  group('Gemini through the API', () {
    RemoteAssistant remote(
      Future<http.Response> Function(http.Request) handler,
    ) => RemoteAssistant(
      ApiClient(
        baseUrl: 'http://api.test',
        token: () => 'token',
        httpClient: MockClient(handler),
      ),
    );
    final history = [
      const ChatMessage(role: ChatRole.user, text: 'hello'),
      const ChatMessage(role: ChatRole.assistant, text: 'busy', failed: true),
      const ChatMessage(role: ChatRole.user, text: 'How does a sponsor pay?'),
    ];

    test('sends the conversation without failure notices', () async {
      late Map<String, dynamic> sent;
      final assistant = remote((request) async {
        sent = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response.bytes(
          utf8.encode(jsonEncode({'reply': 'من جيميني'})),
          200,
        );
      });
      expect(await assistant.reply(history, knowledge('en')), 'من جيميني');
      expect(sent['messages'], [
        {'role': 'user', 'text': 'hello'},
        {'role': 'user', 'text': 'How does a sponsor pay?'},
      ]);
    });

    test('answers on the device while the server has no Gemini key', () async {
      final assistant = remote(
        (_) async => http.Response(
          jsonEncode({
            'error': 'notConfigured',
            'missing': ['GEMINI_API_KEY'],
          }),
          503,
        ),
      );
      expect(
        await assistant.reply(history, knowledge('en')),
        lookupAppLocalizations(const Locale('en')).faq2A,
      );
    });

    test('a used-up quota is reported, not hidden', () async {
      final assistant = remote(
        (_) async => http.Response(jsonEncode({'error': 'assistantBusy'}), 503),
      );
      await expectLater(
        assistant.reply(history, knowledge('en')),
        throwsA(
          isA<ApiException>().having((e) => e.code, 'code', 'assistantBusy'),
        ),
      );
    });
  });

  testWidgets('the chat screen answers a suggested question', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          restaurantRepositoryProvider.overrideWithValue(repository),
          assistantRepositoryProvider.overrideWithValue(
            const OnDeviceAssistant(),
          ),
        ],
        child: MaterialApp(
          theme: buildAppTheme(),
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const AssistantPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(AssistantStrings.ar.greeting), findsOneWidget);
    await tester.tap(find.text(AssistantStrings.ar.restaurantsNowQuestion));
    await tester.pumpAndSettle();
    expect(
      find.textContaining(AssistantStrings.ar.restaurantsNowIntro),
      findsOneWidget,
    );
    expect(find.textContaining('دار عزوتي'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'كيف أستلم وجبتي؟');
    await tester.pump();
    await tester.tap(find.byTooltip(AssistantStrings.ar.send));
    await tester.pumpAndSettle();
    expect(
      find.text(lookupAppLocalizations(const Locale('ar')).faq3A),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
