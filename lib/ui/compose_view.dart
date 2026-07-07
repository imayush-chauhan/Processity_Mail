import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';

class ComposeView extends StatelessWidget {
  const ComposeView({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isReply = state.composeMode == ComposeMode.reply;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              Text(isReply ? 'Reply' : 'New message',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              const Spacer(),
              TextButton.icon(
                onPressed: () => state.setView(MailView.inbox),
                icon: const Icon(Icons.close, size: 18),
                label: const Text('Discard'),
              ),
            ],
          ),
        ),
        if (state.pendingSend) const _ConfirmBanner(),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            children: [
              TextField(
                controller: state.toController,
                decoration: const InputDecoration(labelText: 'To'),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 10),
              TextField(
                controller: state.ccController,
                decoration: const InputDecoration(labelText: 'Cc (optional)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: state.subjectController,
                decoration: const InputDecoration(labelText: 'Subject'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: state.bodyController,
                decoration: const InputDecoration(
                  labelText: 'Body',
                  alignLabelWithHint: true,
                ),
                minLines: 10,
                maxLines: 20,
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              const Spacer(),
              FilledButton.icon(
                onPressed: state.sending ? null : state.sendCompose,
                icon: state.sending
                    ? const SizedBox(
                        width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.send, size: 18),
                label: Text(isReply ? 'Send reply' : 'Send'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Human-in-the-loop: the assistant filled this email but will NOT send it until
/// the user reviews and confirms.
class _ConfirmBanner extends StatelessWidget {
  const _ConfirmBanner();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.auto_awesome, size: 18, color: scheme.onTertiaryContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'The assistant prepared this email. Review the details and press Send.',
              style: TextStyle(color: scheme.onTertiaryContainer, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
