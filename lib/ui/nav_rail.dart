import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';

class NavRail extends StatelessWidget {
  const NavRail({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return NavigationRail(
      selectedIndex: _indexFor(state.view),
      onDestinationSelected: (i) {
        switch (i) {
          case 0:
            state.loadInbox();
          case 1:
            state.loadSent();
          case 2:
            state.startNewCompose();
        }
      },
      labelType: NavigationRailLabelType.all,
      leading: Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 8),
        child: _ConnectionDot(connected: state.connected),
      ),
      destinations: const [
        NavigationRailDestination(
          icon: Icon(Icons.inbox_outlined),
          selectedIcon: Icon(Icons.inbox),
          label: Text('Inbox'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.send_outlined),
          selectedIcon: Icon(Icons.send),
          label: Text('Sent'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.edit_outlined),
          selectedIcon: Icon(Icons.edit),
          label: Text('Compose'),
        ),
      ],
    );
  }

  // Detail view came from the inbox → keep Inbox highlighted.
  int _indexFor(MailView view) => switch (view) {
        MailView.inbox || MailView.detail => 0,
        MailView.sent => 1,
        MailView.compose => 2,
      };
}

class _ConnectionDot extends StatelessWidget {
  const _ConnectionDot({required this.connected});

  final bool connected;

  @override
  Widget build(BuildContext context) {
    final color = connected ? Colors.green : Colors.grey;
    return Tooltip(
      message: connected ? 'Gmail connected' : 'Not connected',
      child: Icon(Icons.circle, size: 12, color: color),
    );
  }
}
