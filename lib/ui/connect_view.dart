import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../state/app_state.dart';

class ConnectView extends StatelessWidget {
  const ConnectView({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final scheme = Theme.of(context).colorScheme;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Card(
          margin: const EdgeInsets.all(24),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.mark_email_read_rounded, size: 56, color: scheme.primary),
                const SizedBox(height: 16),
                const Text('Processity Mail',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(
                  'Connect your Gmail account to read, send, and let the '
                  'assistant drive your inbox.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => _connect(state),
                  icon: const Icon(Icons.login),
                  label: const Text('Connect Gmail'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: state.refreshConnection,
                  child: const Text("I've connected — refresh"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _connect(AppState state) async {
    // Navigate the current tab; the backend redirects back to the app after OAuth.
    await launchUrl(
      Uri.parse(state.api.loginUrl),
      webOnlyWindowName: '_self',
    );
  }
}
