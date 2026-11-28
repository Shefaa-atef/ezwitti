// AI-assisted change: An empty slot for the hackathon assistant. The real app never fills it, so it ships without the assistant; flutter_project/hackathon/lib/main_hackathon.dart overrides it.
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AssistantEntry {
  const AssistantEntry({required this.label, required this.builder});

  /// Tooltip and screen-reader label for the chat button.
  final String Function(BuildContext context) label;
  final WidgetBuilder builder;
}

final assistantEntryProvider = Provider<AssistantEntry?>((ref) => null);
