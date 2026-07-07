import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../utils/format.dart';

class DetailView extends StatelessWidget {
  const DetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final scheme = Theme.of(context).colorScheme;

    if (state.detailLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final email = state.openEmail;
    if (email == null) {
      return const Center(child: Text('No email selected.'));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Toolbar
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Back to list',
                onPressed: () => state.setView(MailView.inbox),
                icon: const Icon(Icons.arrow_back),
              ),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: state.startReplyToOpen,
                icon: const Icon(Icons.reply, size: 18),
                label: const Text('Reply'),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: state.startForwardOpen,
                icon: const Icon(Icons.forward, size: 18),
                label: const Text('Forward'),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            children: [
              Text(email.subject,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: scheme.primaryContainer,
                    child: Text(
                      (email.senderLabel.isNotEmpty ? email.senderLabel[0] : '?').toUpperCase(),
                      style: TextStyle(color: scheme.onPrimaryContainer),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(email.senderLabel,
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                        Text(
                          'to ${email.to}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  Text(formatDate(email.date),
                      style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
                ],
              ),
              const SizedBox(height: 20),
              SelectableText(
                email.bodyText.isNotEmpty ? email.bodyText : email.preview,
                style: const TextStyle(fontSize: 14, height: 1.5),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
