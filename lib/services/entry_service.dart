import 'package:uuid/uuid.dart';

import '../models/entry.dart';
import '../storage/hive_storage.dart';

class EntryService {
  EntryService(this._storage);

  final HiveStorage _storage;
  final _uuid = const Uuid();

  Future<Entry?> entryForDate(String date) async {
    final box = _storage.entriesBox!;
    for (final key in box.keys) {
      final map = box.get(key);
      if (map == null) {
        continue;
      }
      final entry = Entry.fromMap(Map<dynamic, dynamic>.from(map));
      if (entry.date == date) {
        return entry;
      }
    }
    return null;
  }

  List<Entry> allEntries() {
    final box = _storage.entriesBox!;
    final entries = box.values
        .map((map) => Entry.fromMap(Map<dynamic, dynamic>.from(map)))
        .toList();
    entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return entries;
  }

  Future<void> saveEntry(Entry entry) async {
    final box = _storage.entriesBox!;
    await box.put(entry.id, entry.toMap());
  }

  Future<Entry> createEntry({
    required String date,
    required String promptId,
    required String promptText,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final entry = Entry(
      id: _uuid.v4(),
      date: date,
      promptId: promptId,
      promptText: promptText,
      lines: List.filled(3, ''),
      mood: 3,
      tags: <String>[],
      createdAt: now,
      updatedAt: now,
    );
    await saveEntry(entry);
    return entry;
  }

  Future<void> deleteEntry(String id) async {
    await _storage.entriesBox!.delete(id);
  }
}
