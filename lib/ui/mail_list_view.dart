import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import 'filter_bar.dart';
import 'widgets/email_tile.dart';

class MailListView extends StatelessWidget {
  const MailListView({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final scheme = Theme.of(context).colorScheme;
    final isInbox = state.view == MailView.inbox;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Row(
            children: [
              Text(state.listTitle,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(width: 8),
              Text('${state.list.length}',
                  style: TextStyle(color: scheme.onSurfaceVariant)),
            ],
          ),
        ),
        if (isInbox) const FilterBar(),
        if (state.activeFilters.isNotEmpty) _ActiveFilters(filters: state.activeFilters),
        const Divider(height: 1),
        Expanded(child: _body(context, state)),
      ],
    );
  }

  Widget _body(BuildContext context, AppState state) {
    if (state.listLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.list.isEmpty) {
      return Center(
        child: Text('No emails here.',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
      );
    }
    return ListView.separated(
      itemCount: state.list.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final email = state.list[i];
        return EmailTile(
          email: email,
          onTap: () => state.openEmailById(email.id),
        );
      },
    );
  }
}

class _ActiveFilters extends StatelessWidget {
  const _ActiveFilters({required this.filters});

  final Map<String, dynamic> filters;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final e in filters.entries)
            Chip(
              label: Text('${e.key}: ${e.value}'),
              visualDensity: VisualDensity.compact,
            ),
        ],
      ),
    );
  }
}
