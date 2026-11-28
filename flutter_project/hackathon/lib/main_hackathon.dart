// AI-assisted change: Hackathon entry point: the same Ezwitti app with the assistant chat button. The real app starts from lib/main.dart and never imports this folder.
//
// Run:   flutter run -t hackathon/lib/main_hackathon.dart
// Live:  add --dart-define-from-file=config/dart_defines.json (see README).
import 'package:ezwitti/app/app.dart';
import 'package:ezwitti/app/assistant_slot.dart';
import 'package:ezwitti/di/locator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/ai_assistant/presentation/assistant_page.dart';
import 'features/ai_assistant/presentation/assistant_strings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupLocator();
  runApp(
    ProviderScope(
      overrides: [assistantEntryProvider.overrideWithValue(assistantEntry)],
      child: const App(),
    ),
  );
}

final assistantEntry = AssistantEntry(
  label: (context) => AssistantStrings.of(context).title,
  builder: (_) => const AssistantPage(),
);
