// AI-assisted change: Text for the hackathon assistant, kept here rather than in the shared ARB files so the real app carries none of it.
import 'package:flutter/widgets.dart';

class AssistantStrings {
  const AssistantStrings._({
    required this.title,
    required this.greeting,
    required this.hint,
    required this.send,
    required this.privacyNote,
    required this.busy,
    required this.offline,
    required this.failed,
    required this.fallback,
    required this.restaurantsNowQuestion,
    required this.restaurantsNowIntro,
    required this.noneAvailable,
    required this.mealsReady,
    required this.deleteAnswer,
    required this.clear,
  });

  final String title, greeting, hint, send, privacyNote, busy, offline;
  final String failed, fallback, restaurantsNowQuestion, restaurantsNowIntro;
  final String noneAvailable, deleteAnswer, clear;
  final String Function(String count) mealsReady;

  static AssistantStrings of(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'ar' ? ar : en;

  static final ar = AssistantStrings._(
    title: 'مساعد عزوتي',
    greeting:
        'أهلًا! أنا مساعد عزوتي. اسألني عن العزومة واستلام الوجبات والرموز والخصوصية، أو عن المطاعم التي فيها وجبات الآن.',
    hint: 'اكتب سؤالك عن عزوتي',
    send: 'إرسال',
    privacyNote: 'لا تشارك اسمك أو رقمك أو بريدك في المحادثة.',
    busy: 'المساعد مشغول الآن. حاول بعد دقيقة.',
    offline: 'تعذّر الاتصال. تحقّق من الإنترنت وحاول مجددًا.',
    failed: 'تعذّر الحصول على إجابة الآن. حاول مجددًا.',
    fallback:
        'أستطيع مساعدتك في أسئلة عزوتي فقط. جرّب أحد الأسئلة المقترحة، أو افتح «حسابي ← المساعدة والأسئلة الشائعة».',
    restaurantsNowQuestion: 'أي المطاعم فيها وجبات الآن؟',
    restaurantsNowIntro: 'المطاعم التي فيها وجبات جاهزة الآن:',
    noneAvailable: 'لا يوجد مطعم فيه وجبات جاهزة الآن. تحقّق لاحقًا.',
    mealsReady: (count) => '$count وجبات جاهزة',
    deleteAnswer:
        'من «حسابي ← الخصوصية والبيانات ← حذف الحساب». ستكتب كلمة التأكيد ثم يُحذف ملفك وإعداداتك ونشاطك نهائيًا.',
    clear: 'محادثة جديدة',
  );

  static final en = AssistantStrings._(
    title: 'Ezwitti assistant',
    greeting:
        'Hi! I am the Ezwitti assistant. Ask me about sponsoring, collecting meals, codes and privacy, or which restaurants have meals right now.',
    hint: 'Ask about Ezwitti',
    send: 'Send',
    privacyNote: 'Do not share your name, number or email in the chat.',
    busy: 'The assistant is busy right now. Try again in a minute.',
    offline: 'Could not connect. Check your internet and try again.',
    failed: 'Could not get an answer right now. Try again.',
    fallback:
        'I can only help with Ezwitti questions. Try one of the suggestions, or open Account → Help and FAQ.',
    restaurantsNowQuestion: 'Which restaurants have meals now?',
    restaurantsNowIntro: 'Restaurants with meals ready now:',
    noneAvailable:
        'No restaurant has meals ready right now. Check again later.',
    mealsReady: (count) => '$count meals ready',
    deleteAnswer:
        'Go to Account → Privacy and data → Delete account. You type the confirmation word, then your profile, settings and activity are removed for good.',
    clear: 'New chat',
  );
}
