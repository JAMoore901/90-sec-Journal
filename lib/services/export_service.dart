import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/entry.dart';

class ExportService {
  Future<void> exportEntries(List<Entry> entries) async {
    final buffer = StringBuffer();
    for (final entry in entries) {
      buffer.writeln('Date: ${entry.date}');
      buffer.writeln('Mood: ${entry.mood}/5');
      buffer.writeln('Prompt: ${entry.promptText}');
      buffer.writeln('Lines:');
      for (final line in entry.lines) {
        buffer.writeln('- ${line.trim()}');
      }
      if (entry.tags.isNotEmpty) {
        buffer.writeln('Tags: ${entry.tags.join(', ')}');
      }
      buffer.writeln('---');
    }

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/90-second-journal-export.txt');
    await file.writeAsString(buffer.toString());

    await Share.shareXFiles([XFile(file.path)], text: '90-Second Journal Export');
  }
}
