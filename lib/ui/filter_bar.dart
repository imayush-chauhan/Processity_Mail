import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';

/// UI filter controls (keyword, sender, date range, unread) — the same filters
/// the assistant can set via natural language, exercised through the UI here.
class FilterBar extends StatefulWidget {
  const FilterBar({super.key});

  @override
  State<FilterBar> createState() => _FilterBarState();
}

class _FilterBarState extends State<FilterBar> {
  final _keyword = TextEditingController();
  final _sender = TextEditingController();
  String _datePreset = 'any';
  bool _unreadOnly = false;

  static const _presets = {
    'any': 'Any time',
    '1d': 'Today',
    '7d': 'Last 7 days',
    '30d': 'Last 30 days',
  };

  @override
  void dispose() {
    _keyword.dispose();
    _sender.dispose();
    super.dispose();
  }

  void _apply() {
    final filters = <String, dynamic>{
      if (_keyword.text.trim().isNotEmpty) 'q': _keyword.text.trim(),
      if (_sender.text.trim().isNotEmpty) 'sender': _sender.text.trim(),
      if (_datePreset != 'any') 'newer_than': _datePreset,
      if (_unreadOnly) 'unread': true,
    };
    context.read<AppState>().applyFilters(filters);
  }

  void _clear() {
    setState(() {
      _keyword.clear();
      _sender.clear();
      _datePreset = 'any';
      _unreadOnly = false;
    });
    context.read<AppState>().loadInbox();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: 180,
            child: TextField(
              controller: _keyword,
              onSubmitted: (_) => _apply(),
              decoration: const InputDecoration(
                labelText: 'Keyword',
                prefixIcon: Icon(Icons.search, size: 18),
              ),
            ),
          ),
          SizedBox(
            width: 170,
            child: TextField(
              controller: _sender,
              onSubmitted: (_) => _apply(),
              decoration: const InputDecoration(
                labelText: 'From',
                prefixIcon: Icon(Icons.person_outline, size: 18),
              ),
            ),
          ),
          SizedBox(
            width: 150,
            child: DropdownButtonFormField<String>(
              initialValue: _datePreset,
              decoration: const InputDecoration(labelText: 'Date'),
              items: [
                for (final e in _presets.entries)
                  DropdownMenuItem(value: e.key, child: Text(e.value)),
              ],
              onChanged: (v) => setState(() => _datePreset = v ?? 'any'),
            ),
          ),
          FilterChip(
            label: const Text('Unread'),
            selected: _unreadOnly,
            onSelected: (v) => setState(() => _unreadOnly = v),
          ),
          FilledButton.tonal(onPressed: _apply, child: const Text('Apply')),
          TextButton(onPressed: _clear, child: const Text('Clear')),
        ],
      ),
    );
  }
}
