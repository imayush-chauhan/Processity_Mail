import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/assistant.dart';
import '../state/app_state.dart';
import 'widgets/email_preview_card.dart';

/// The assistant sidebar — the primary evaluation surface. Users type natural
/// language; the reply appears here (with rich email cards) while the *main UI*
/// is driven by the returned actions.
class AssistantPanel extends StatefulWidget {
  const AssistantPanel({super.key});

  @override
  State<AssistantPanel> createState() => _AssistantPanelState();
}

class _AssistantPanelState extends State<AssistantPanel> {
  final _input = TextEditingController();
  final _scroll = ScrollController();

  static const _suggestions = [
    "Send an email to john@example.com with subject 'Meeting Tomorrow' and body 'Let's meet at 3pm'",
    'Show me emails from the last 10 days',
    'Show only unread emails from this week',
    'Open the latest email from David',
  ];

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send([String? preset]) {
    final text = preset ?? _input.text;
    if (text.trim().isEmpty) return;
    _input.clear();
    context.read<AppState>().sendAssistantMessage(text);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final scheme = Theme.of(context).colorScheme;

    return Container(
      color: scheme.surfaceContainerLow,
      child: Column(
        children: [
          _header(scheme),
          const Divider(height: 1),
          Expanded(
            child: state.chat.isEmpty
                ? _empty(context)
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.all(12),
                    itemCount: state.chat.length,
                    itemBuilder: (context, i) => _Bubble(message: state.chat[i]),
                  ),
          ),
          if (state.assistantBusy)
            const LinearProgressIndicator(minHeight: 2),
          _composer(context, state),
        ],
      ),
    );
  }

  Widget _header(ColorScheme scheme) => Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(Icons.auto_awesome, color: scheme.primary),
            const SizedBox(width: 8),
            const Text('Assistant', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          ],
        ),
      );

  Widget _empty(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Ask me to drive your inbox:',
            style: TextStyle(color: scheme.onSurfaceVariant)),
        const SizedBox(height: 12),
        for (final s in _suggestions)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ActionChip(
              label: Text(s, style: const TextStyle(fontSize: 12)),
              onPressed: () => _send(s),
            ),
          ),
      ],
    );
  }

  Widget _composer(BuildContext context, AppState state) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _input,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                decoration: const InputDecoration(
                  hintText: 'Message the assistant…',
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: state.assistantBusy ? null : () => _send(),
              icon: const Icon(Icons.send),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isUser = message.role == ChatRole.user;
    final state = context.read<AppState>();

    final opened = message.openedEmail;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        constraints: const BoxConstraints(maxWidth: 300),
        decoration: BoxDecoration(
          color: isUser ? scheme.primary : scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.text.isNotEmpty)
              Text(
                message.text,
                style: TextStyle(
                  color: isUser ? scheme.onPrimary : scheme.onSurface,
                  fontSize: 13.5,
                ),
              ),
            // Rich rendering: preview cards for search results / opened email.
            for (final email in message.emails)
              EmailPreviewCard(email: email, onTap: () => state.openEmailById(email.id)),
            if (opened != null)
              EmailPreviewCard(email: opened, onTap: () => state.openEmailById(opened.id)),
          ],
        ),
      ),
    );
  }
}
