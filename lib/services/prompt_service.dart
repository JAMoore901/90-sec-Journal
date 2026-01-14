import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';

import '../models/prompt.dart';
import '../utils/date_utils.dart';
import 'settings_service.dart';

class PromptService {
  PromptService(this._settingsService);

  final SettingsService _settingsService;
  List<Prompt> _prompts = [];

  List<Prompt> get prompts => _prompts;

  Future<void> loadPrompts() async {
    final raw = await rootBundle.loadString('assets/prompts.json');
    final data = jsonDecode(raw) as List<dynamic>;
    _prompts = data
        .map((item) => Prompt.fromMap(item as Map<String, dynamic>))
        .toList();
  }

  Prompt defaultPrompt(DateTime date) {
    if (_prompts.isEmpty) {
      throw StateError('Prompts not loaded');
    }
    final index = dayOfYear(date) % _prompts.length;
    return _prompts[index];
  }

  Prompt promptForDate(DateTime date) {
    final overrideId = _settingsService.promptOverrideForDate(date);
    if (overrideId != null) {
      return _prompts.firstWhere((prompt) => prompt.id == overrideId,
          orElse: () => defaultPrompt(date));
    }
    return defaultPrompt(date);
  }

  Prompt inspireMe(DateTime date) {
    if (_prompts.length <= 1) {
      return defaultPrompt(date);
    }
    final random = Random.secure();
    final excluded = _settingsService.recentPromptIds();
    final current = promptForDate(date).id;
    final candidates = _prompts
        .where((prompt) => prompt.id != current)
        .where((prompt) => !excluded.contains(prompt.id))
        .toList();

    final fallback = _prompts.where((prompt) => prompt.id != current).toList();
    final list = candidates.isNotEmpty ? candidates : fallback;
    final prompt = list[random.nextInt(list.length)];
    _settingsService.setPromptOverride(date, prompt.id);
    _settingsService.trackRecentPrompt(prompt.id);
    return prompt;
  }
}
