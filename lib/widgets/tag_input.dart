import 'package:flutter/material.dart';

class TagInput extends StatefulWidget {
  const TagInput({
    super.key,
    required this.tags,
    required this.onChanged,
  });

  final List<String> tags;
  final ValueChanged<List<String>> onChanged;

  @override
  State<TagInput> createState() => _TagInputState();
}

class _TagInputState extends State<TagInput> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addTag() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      return;
    }
    if (widget.tags.length >= 3) {
      return;
    }
    final updated = [...widget.tags];
    if (!updated.contains(text)) {
      updated.add(text);
      widget.onChanged(updated);
    }
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          children: widget.tags
              .map(
                (tag) => Chip(
                  label: Text(tag),
                  onDeleted: () {
                    final updated = [...widget.tags]..remove(tag);
                    widget.onChanged(updated);
                  },
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                decoration: const InputDecoration(
                  labelText: 'Add a tag',
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: _addTag,
              child: const Text('Add'),
            ),
          ],
        ),
      ],
    );
  }
}
