// AI-assisted change: The hackathon chat screen: greeting and suggested questions, ink and mist bubbles, a typing indicator, and a composer with a privacy reminder. Right-to-left aware.
import 'package:ezwitti/core/theme/app_theme.dart';
import 'package:ezwitti/features/meal_sponsorships/providers/meal_flow_providers.dart';
import 'package:ezwitti/shared/widgets/app_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/assistant_repository.dart';
import '../domain/models/chat_message.dart';
import '../providers/assistant_providers.dart';
import 'assistant_strings.dart';

class AssistantPage extends ConsumerStatefulWidget {
  const AssistantPage({super.key});
  @override
  ConsumerState<AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends ConsumerState<AssistantPage> {
  final _input = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  AssistantKnowledge _knowledge() => AssistantKnowledge(
    l10n: l10n(context),
    strings: AssistantStrings.of(context),
    language: language(context),
    restaurants: ref.read(restaurantRepositoryProvider).restaurants,
    inventory: ref.read(mealFlowProvider).inventory,
  );

  Future<void> _send(String text) async {
    if (text.trim().isEmpty) return;
    HapticFeedback.selectionClick();
    _input.clear();
    setState(() {});
    final sending = ref
        .read(assistantProvider.notifier)
        .send(text, _knowledge());
    _scrollToEnd();
    await sending;
    _scrollToEnd();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: AppMotion.of(context, AppMotion.base),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AssistantStrings.of(context);
    final s = l10n(context);
    final state = ref.watch(assistantProvider);
    final suggestions = [
      strings.restaurantsNowQuestion,
      s.faq3Q,
      s.faq2Q,
      s.faq5Q,
    ];
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            const _AssistantMark(size: 36),
            const SizedBox(width: 10),
            Flexible(child: Text(strings.title)),
          ],
        ),
        actions: [
          if (state.messages.isNotEmpty)
            IconButton(
              tooltip: strings.clear,
              onPressed: state.sending
                  ? null
                  : () => ref.read(assistantProvider.notifier).clear(),
              icon: const Icon(Icons.refresh),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              controller: _scroll,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              children: [
                _Bubble(
                  message: ChatMessage(
                    role: ChatRole.assistant,
                    text: strings.greeting,
                  ),
                ),
                if (state.messages.isEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final question in suggestions)
                        _Suggestion(
                          text: question,
                          onTap: () => _send(question),
                        ),
                    ],
                  ),
                ],
                for (final message in state.messages) _Bubble(message: message),
                if (state.sending) const _TypingBubble(),
              ],
            ),
          ),
          _Composer(
            controller: _input,
            hint: strings.hint,
            sendLabel: strings.send,
            note: strings.privacyNote,
            sending: state.sending,
            onChanged: () => setState(() {}),
            onSend: () => _send(_input.text),
          ),
        ],
      ),
    );
  }
}

/// Ink circle with an olive spark: the assistant's mark.
class _AssistantMark extends StatelessWidget {
  const _AssistantMark({this.size = 30});
  final double size;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(
      color: AppColors.ink,
      shape: BoxShape.circle,
    ),
    child: Icon(
      Icons.auto_awesome,
      size: size * .5,
      color: AppColors.oliveLight,
    ),
  );
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});
  final ChatMessage message;
  @override
  Widget build(BuildContext context) {
    final mine = message.role == ChatRole.user;
    final background = mine
        ? AppColors.ink
        : message.failed
        ? AppColors.claySoft
        : AppColors.mist;
    final foreground = mine
        ? AppColors.paper
        : message.failed
        ? AppColors.clay
        : AppColors.ink;
    const round = Radius.circular(20);
    const tail = Radius.circular(6);
    return Align(
      alignment: mine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * .8,
        ),
        child: Container(
          margin: const EdgeInsets.only(top: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadiusDirectional.only(
              topStart: round,
              topEnd: round,
              bottomStart: mine ? round : tail,
              bottomEnd: mine ? tail : round,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (message.failed) ...[
                Icon(Icons.info_outline, size: 18, color: foreground),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: SelectableText(
                  message.text,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 15,
                    height: 1.55,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Suggestion extends StatelessWidget {
  const _Suggestion({required this.text, required this.onTap});
  final String text;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.paper,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.north_east, size: 14, color: AppColors.olive),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Three dots that rise in turn while the answer is on its way.
class _TypingBubble extends StatefulWidget {
  const _TypingBubble();
  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MediaQuery.disableAnimationsOf(context) && !_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: const BoxDecoration(
        color: AppColors.mist,
        borderRadius: BorderRadiusDirectional.only(
          topStart: Radius.circular(20),
          topEnd: Radius.circular(20),
          bottomEnd: Radius.circular(20),
          bottomStart: Radius.circular(6),
        ),
      ),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(width: 5),
              Transform.translate(
                offset: Offset(
                  0,
                  -4 *
                      Curves.easeInOut.transform(
                        (1 - ((_controller.value * 3 - i) % 3 - .5).abs() * 2)
                            .clamp(0.0, 1.0),
                      ),
                ),
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: i == 1 ? AppColors.olive : AppColors.muted,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.hint,
    required this.sendLabel,
    required this.note,
    required this.sending,
    required this.onChanged,
    required this.onSend,
  });
  final TextEditingController controller;
  final String hint, sendLabel, note;
  final bool sending;
  final VoidCallback onChanged, onSend;
  @override
  Widget build(BuildContext context) {
    final canSend = !sending && controller.text.trim().isNotEmpty;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.paper,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    minLines: 1,
                    maxLines: 4,
                    maxLength: 1000,
                    textInputAction: TextInputAction.send,
                    onChanged: (_) => onChanged(),
                    onSubmitted: (_) => canSend ? onSend() : null,
                    decoration: InputDecoration(
                      hintText: hint,
                      counterText: '',
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(color: AppColors.ink),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: sendLabel,
                  onPressed: canSend ? onSend : null,
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.ink,
                    foregroundColor: AppColors.paper,
                    disabledBackgroundColor: AppColors.mist,
                    disabledForegroundColor: AppColors.faint,
                    minimumSize: const Size(50, 50),
                  ),
                  icon: const Icon(Icons.arrow_upward),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(
                  Icons.lock_outline,
                  size: 13,
                  color: AppColors.faint,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    note,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
