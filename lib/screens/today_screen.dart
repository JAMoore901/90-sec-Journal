import 'package:flutter/material.dart';

import '../app.dart';
import '../models/entry.dart';
import '../models/prompt.dart';
import '../utils/date_utils.dart';
import '../widgets/mood_selector.dart';
import '../widgets/tag_input.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key, required this.services});

  final AppServices services;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  Entry? _entry;
  Prompt? _prompt;
  final _lineControllers =
      List.generate(3, (_) => TextEditingController());
  int _mood = 3;
  List<String> _tags = [];
  bool _loading = true;
  bool _saving = false;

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

  Future<void> _load() async {
    final today = formatDate(DateTime.now());
    final existing = await widget.services.entryService.entryForDate(today);
    final prompt = widget.services.promptService.promptForDate(DateTime.now());
    if (existing == null) {
      final entry = await widget.services.entryService.createEntry(
        date: today,
        promptId: prompt.id,
        promptText: prompt.text,
      );
      _setEntry(entry, prompt);
    } else {
      if (existing.promptId != prompt.id) {
        final updated = existing.copyWith(
          promptId: prompt.id,
          promptText: prompt.text,
          updatedAt: DateTime.now().millisecondsSinceEpoch,
        );
        await widget.services.entryService.saveEntry(updated);
        _setEntry(updated, prompt);
      } else {
        _setEntry(existing, prompt);
      }
    }
    setState(() {
      _loading = false;
    });
  }

  void _setEntry(Entry entry, Prompt prompt) {
    _entry = entry;
    _prompt = prompt;
    for (var i = 0; i < 3; i++) {
      _lineControllers[i].text = entry.lines[i];
    }
    _mood = entry.mood;
    _tags = [...entry.tags];
  }

  Future<void> _save() async {
    if (_entry == null || _prompt == null) {
      return;
    }
    setState(() {
      _saving = true;
    });
    final now = DateTime.now().millisecondsSinceEpoch;
    final updated = _entry!.copyWith(
      promptId: _prompt!.id,
      promptText: _prompt!.text,
      lines: _lineControllers.map((c) => c.text.trim()).toList(),
      mood: _mood,
      tags: _tags,
      updatedAt: now,
    );
    await widget.services.entryService.saveEntry(updated);
    _entry = updated;
    setState(() {
      _saving = false;
    });
  }

  Future<void> _inspireMe() async {
    final prompt = widget.services.promptService.inspireMe(DateTime.now());
    setState(() {
      _prompt = prompt;
    });
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              formatDate(DateTime.now()),
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 12),
            Text(
              _prompt?.text ?? '',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: _inspireMe,
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Inspire me'),
              ),
            ),
            const SizedBox(height: 16),
            ...List.generate(3, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextField(
                  controller: _lineControllers[index],
                  maxLength: 120,
                  onChanged: (_) => _save(),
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
                _save();
              },
            ),
            const SizedBox(height: 16),
            Text(
              'Tags (up to 3)',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            TagInput(
              tags: _tags,
              onChanged: (tags) {
                setState(() {
                  _tags = tags;
                });
                _save();
              },
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Saving...' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }
}
