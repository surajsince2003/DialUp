import 'package:flutter/material.dart';

class TemplateEditor extends StatefulWidget {
  final List<String> templates;
  final ValueChanged<String> onPick;
  final ValueChanged<List<String>> onChanged;

  const TemplateEditor({
    super.key,
    required this.templates,
    required this.onPick,
    required this.onChanged,
  });

  @override
  State<TemplateEditor> createState() => _TemplateEditorState();
}

class _TemplateEditorState extends State<TemplateEditor> {
  late List<String> _list;
  final TextEditingController _newCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _list = List.of(widget.templates);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Quick Templates', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _list.map((t) => ActionChip(label: Text(t), onPressed: () => widget.onPick(t))).toList(),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _newCtrl,
                decoration: const InputDecoration(hintText: 'Add new template...'),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () {
                final v = _newCtrl.text.trim();
                if (v.isEmpty) return;
                setState(() => _list.add(v));
                _newCtrl.clear();
                widget.onChanged(_list);
              },
              child: const Text('Add'),
            )
          ],
        ),
      ],
    );
  }
}
