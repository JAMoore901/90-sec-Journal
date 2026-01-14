import 'package:flutter/material.dart';

import '../app.dart';
import '../models/entry.dart';
import '../widgets/mood_selector.dart';
import '../widgets/tag_input.dart';

class EntryDetailScreen extends StatefulWidget {
  const EntryDetailScreen({
    super.key,
    required this.services,
    required this.entryId,
  });

  final AppServices services;
  final String entryId;

  @override
  State<EntryDetailScreen> createState() => _EntryDetailScreenState();
}

class _EntryDetailScreenState extends State<EntryDetailScreen> {
  Entry? _entry;
  final _lineControllers =
      List.generate(3, (_) => TextEditingController());
  int _mood = 3;
  List<String> _tags = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final controller in _lineControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _load() {
    final entry = widget.services.entryService
        .allEntries()
        .firstWhere((e) => e.id == widget.entryId);
    _entry = entry;
    for (var i = 0; i < 3; i++) {
      _lineControllers[i].text = entry.lines[i];
    }
    _mood = entry.mood;
    _tags = [...entry.tags];
  }

  Future<void> _save() async {
    if (_entry == null) {
      return;
    }
    final updated = _entry!.copyWith(
      lines: _lineControllers.map((c) => c.text.trim()).toList(),
      mood: _mood,
      tags: _tags,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    await widget.services.entryService.saveEntry(updated);
    _entry = updated;
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete entry?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.services.entryService.deleteEntry(widget.entryId);
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final entry = _entry;
    if (entry == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(entry.date),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _delete,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            entry.promptText,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          ...List.generate(3, (index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TextField(
                controller: _lineControllers[index],
                maxLength: 120,
                decoration: InputDecoration(
                  labelText: 'Line ${index + 1}',
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
          Text(
            'Mood',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          MoodSelector(
            value: _mood,
            onChanged: (value) {
              setState(() {
                _mood = value;
              });
            },
          ),
          const SizedBox(height: 16),
          TagInput(
            tags: _tags,
            onChanged: (tags) {
              setState(() {
                _tags = tags;
              });
            },
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () async {
              await _save();
              if (mounted) {
                Navigator.pop(context);
              }
            },
            child: const Text('Save changes'),
          ),
        ],
      ),
    );
  }
}
