import 'package:flutter/material.dart';

import '../app.dart';
import '../models/entry.dart';
import 'entry_detail_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.services});

  final AppServices services;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _searchController = TextEditingController();
  List<Entry> _entries = [];

  @override
  void initState() {
    super.initState();
    _load();
    _searchController.addListener(_filter);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _load() {
    setState(() {
      _entries = widget.services.entryService.allEntries();
    });
  }

  void _filter() {
    final query = _searchController.text.toLowerCase();
    final all = widget.services.entryService.allEntries();
    if (query.isEmpty) {
      setState(() {
        _entries = all;
      });
      return;
    }
    setState(() {
      _entries = all.where((entry) {
        final lineMatch = entry.lines.any(
          (line) => line.toLowerCase().contains(query),
        );
        final tagMatch =
            entry.tags.any((tag) => tag.toLowerCase().contains(query));
        return lineMatch || tagMatch || entry.date.contains(query);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                labelText: 'Search lines or tags',
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _entries.isEmpty
                  ? const Center(
                      child: Text('No entries yet.'),
                    )
                  : ListView.separated(
                      itemCount: _entries.length,
                      separatorBuilder: (_, __) => const Divider(),
                      itemBuilder: (context, index) {
                        final entry = _entries[index];
                        return ListTile(
                          title: Text(entry.date),
                          subtitle: Text(
                            entry.lines.firstWhere(
                              (line) => line.isNotEmpty,
                              orElse: () => 'No content yet',
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Text('Mood ${entry.mood}/5'),
                          onTap: () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => EntryDetailScreen(
                                  services: widget.services,
                                  entryId: entry.id,
                                ),
                              ),
                            );
                            _load();
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
