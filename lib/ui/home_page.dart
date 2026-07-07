import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import 'assistant_panel.dart';
import 'compose_view.dart';
import 'connect_view.dart';
import 'detail_view.dart';
import 'mail_list_view.dart';
import 'nav_rail.dart';

/// Wide-layout breakpoint: below this the assistant moves into an end drawer.
const double _kWide = 900;

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  ScaffoldMessengerState? _messenger;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = context.read<AppState>();
      state.onNotify = _showSnack;
      state.init();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _messenger = ScaffoldMessenger.of(context);
  }

  void _showSnack(String message) {
    _messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    if (state.checkingAuth) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!state.connected) {
      return const Scaffold(body: ConnectView());
    }

    final wide = MediaQuery.sizeOf(context).width >= _kWide;
    return Scaffold(
      appBar: _AppBar(showAssistantButton: !wide),
      endDrawer: wide
          ? null
          : const Drawer(width: 380, child: SafeArea(child: AssistantPanel())),
      body: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: const [
                NavRail(),
                VerticalDivider(width: 1),
                Expanded(child: _MainContent()),
                VerticalDivider(width: 1),
                SizedBox(width: 380, child: AssistantPanel()),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: const [
                NavRail(),
                VerticalDivider(width: 1),
                Expanded(child: _MainContent()),
              ],
            ),
    );
  }
}

class _MainContent extends StatelessWidget {
  const _MainContent();

  @override
  Widget build(BuildContext context) {
    final view = context.select<AppState, MailView>((s) => s.view);
    return switch (view) {
      MailView.inbox || MailView.sent => const MailListView(),
      MailView.detail => const DetailView(),
      MailView.compose => const ComposeView(),
    };
  }
}

class _AppBar extends StatelessWidget implements PreferredSizeWidget {
  const _AppBar({required this.showAssistantButton});

  final bool showAssistantButton;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final scheme = Theme.of(context).colorScheme;
    return AppBar(
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.mark_email_unread_rounded, color: scheme.primary),
          const SizedBox(width: 8),
          const Text('Processity Mail', style: TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'Toggle theme',
          onPressed: state.toggleTheme,
          icon: const Icon(Icons.brightness_6_outlined),
        ),
        IconButton(
          tooltip: 'Refresh inbox',
          onPressed: state.loadInbox,
          icon: const Icon(Icons.refresh),
        ),
        if (showAssistantButton)
          Builder(
            builder: (context) => IconButton(
              tooltip: 'Assistant',
              onPressed: () => Scaffold.of(context).openEndDrawer(),
              icon: const Icon(Icons.auto_awesome),
            ),
          ),
        const SizedBox(width: 8),
      ],
    );
  }
}
