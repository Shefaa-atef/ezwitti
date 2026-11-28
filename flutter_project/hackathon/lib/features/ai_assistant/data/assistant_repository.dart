// AI-assisted change: Where answers come from: Gemini through the backend in live mode, or the app's own FAQ text and restaurant data on the device. Live mode falls back to on-device answers while the server has no Gemini key.
import 'package:ezwitti/l10n/app_localizations.dart';
import 'package:ezwitti/features/restaurants/domain/models/restaurant.dart';
import 'package:ezwitti/repository/remote/network/api_client.dart';

import '../domain/models/chat_message.dart';
import '../presentation/assistant_strings.dart';

/// What an on-device answer may draw on.
class AssistantKnowledge {
  const AssistantKnowledge({
    required this.l10n,
    required this.strings,
    required this.language,
    required this.restaurants,
    required this.inventory,
  });
  final AppLocalizations l10n;
  final AssistantStrings strings;
  final String language;
  final List<Restaurant> restaurants;
  final Map<int, int> inventory;
}

abstract class AssistantRepository {
  Future<String> reply(List<ChatMessage> history, AssistantKnowledge knowledge);
}

/// Answers from the FAQ, help text and the restaurant list already in the
/// app. Picks the topic whose keywords overlap the question most.
class OnDeviceAssistant implements AssistantRepository {
  const OnDeviceAssistant();

  static final _topics = <(List<String>, String Function(AssistantKnowledge))>[
    (
      [
        'restaurant',
        'restaurants',
        'available',
        'now',
        'open',
        'where',
        'مطعم',
        'مطاعم',
        'المطاعم',
        'متاح',
        'متاحة',
        'الآن',
        'اين',
        'أين',
      ],
      _restaurantsNow,
    ),
    (
      ['delete', 'remove', 'account', 'حذف', 'احذف', 'الحساب', 'حسابي'],
      (k) => k.strings.deleteAnswer,
    ),
    (
      [
        'expire',
        'expired',
        'expiry',
        'minutes',
        'renew',
        'صلاحية',
        'انتهت',
        'دقائق',
        'تجديد',
      ],
      (k) => k.l10n.faq4A,
    ),
    (
      [
        'name',
        'privacy',
        'private',
        'see',
        'data',
        'اسمي',
        'الخصوصية',
        'يرى',
        'بياناتي',
        'خصوصية',
      ],
      (k) => k.l10n.faq5A,
    ),
    (
      [
        'pay',
        'payment',
        'sponsor',
        'sponsoring',
        'invite',
        'treat',
        'دفع',
        'ادفع',
        'يدفع',
        'عازم',
        'العازم',
        'أدعو',
        'ادعو',
        'الدفع',
      ],
      (k) => k.l10n.faq2A,
    ),
    (
      [
        'collect',
        'pickup',
        'pick',
        'receive',
        'code',
        'qr',
        'guest',
        'استلم',
        'أستلم',
        'استلام',
        'وجبتي',
        'معزوم',
        'رمز',
        'الرمز',
      ],
      (k) => k.l10n.faq3A,
    ),
    (
      [
        // Only words that name Ezwitti itself; generic words such as
        // "what" or "how" would match every off-topic question.
        'ezwitti',
        'works',
        'ماهي',
        'عزوتي',
        'فكرة',
        'تعمل',
      ],
      (k) => '${k.l10n.faq1A} ${k.l10n.aboutBody}',
    ),
  ];

  static String _restaurantsNow(AssistantKnowledge k) {
    final ready =
        [
          for (final r in k.restaurants)
            if (r.open && (k.inventory[r.id] ?? 0) > 0) r,
        ]..sort(
          (a, b) => (k.inventory[b.id] ?? 0).compareTo(k.inventory[a.id] ?? 0),
        );
    if (ready.isEmpty) return k.strings.noneAvailable;
    final lines = [
      for (final r in ready)
        '• ${r.name(k.language)} (${r.area(k.language)}): '
            '${k.strings.mealsReady('${k.inventory[r.id]}')}',
    ];
    return '${k.strings.restaurantsNowIntro}\n${lines.join('\n')}';
  }

  static List<String> _words(String text) => text
      .toLowerCase()
      .replaceAll(RegExp('[ً-ٟـ]'), '') // Arabic diacritics, tatweel
      .split(RegExp(r'[^\p{L}\p{N}]+', unicode: true))
      .where((w) => w.isNotEmpty)
      .toList();

  @override
  Future<String> reply(
    List<ChatMessage> history,
    AssistantKnowledge knowledge,
  ) async {
    final words = _words(history.last.text);
    var best = 0;
    String Function(AssistantKnowledge)? answer;
    for (final (keywords, build) in _topics) {
      final score = words
          .where(
            (w) => keywords.any(
              (k) => w == k || (k.length > 3 && w.startsWith(k)),
            ),
          )
          .length;
      if (score > best) {
        best = score;
        answer = build;
      }
    }
    return answer?.call(knowledge) ?? knowledge.strings.fallback;
  }
}

/// Gemini through `POST /api/assistant/chat`. While the server has no
/// Gemini key it answers from the device instead.
class RemoteAssistant implements AssistantRepository {
  const RemoteAssistant(this.api, {this.fallback = const OnDeviceAssistant()});
  final ApiClient api;
  final AssistantRepository fallback;

  @override
  Future<String> reply(
    List<ChatMessage> history,
    AssistantKnowledge knowledge,
  ) async {
    final messages = [
      for (final message in history)
        if (!message.failed) message.toJson(),
    ];
    try {
      final body = await api.post('/api/assistant/chat', {
        'messages': messages.length > 20
            ? messages.sublist(messages.length - 20)
            : messages,
      });
      return (body as Map<String, dynamic>)['reply'] as String;
    } on ApiException catch (error) {
      // TODO(setup): set GEMINI_API_KEY in backend_&_ai/.env and run
      // `npm run start:hackathon` for Gemini answers.
      if (error.code == 'notConfigured' || error.status == 404) {
        return fallback.reply(history, knowledge);
      }
      rethrow;
    }
  }
}
