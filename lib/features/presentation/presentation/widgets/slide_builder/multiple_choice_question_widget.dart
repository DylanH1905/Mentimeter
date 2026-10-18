import 'package:flutter/material.dart';

import 'slide_builder_fields.dart';

class MultipleChoiceQuestionWidget extends StatelessWidget {
  const MultipleChoiceQuestionWidget({super.key, required this.options, required this.allowMultiple, required this.onChanged, required this.onAllowMultipleChanged, required this.onAddOption, required this.onRemoveOption});
  final List<TextEditingController> options;
  final bool allowMultiple;
  final VoidCallback onChanged;
  final ValueChanged<bool> onAllowMultipleChanged;
  final VoidCallback onAddOption;
  final ValueChanged<int> onRemoveOption;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Expanded(child: const SlideBuilderFieldLabel('ANSWER OPTIONS')), Text('${options.length} options', style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant))]),
        const SizedBox(height: 10),
        ...List.generate(options.length, (i) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [
          Container(width: 26, height: 26, alignment: Alignment.center, decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(7)), child: Text(String.fromCharCode(65 + i), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurfaceVariant))),
          const SizedBox(width: 8), Expanded(child: TextField(controller: options[i], onChanged: (_) => onChanged(), decoration: slideBuilderInputDecoration(context, 'Option ${i + 1}'))),
          IconButton(onPressed: options.length <= 2 ? null : () => onRemoveOption(i), icon: const Icon(Icons.close, size: 18), tooltip: 'Remove option'),
        ]))),
        TextButton.icon(onPressed: onAddOption, icon: const Icon(Icons.add, size: 17), label: const Text('Add option')),
        const Divider(height: 22),
        SlideBuilderToggleRow(icon: Icons.check_circle_outline, label: 'Allow multiple selections', value: allowMultiple, onChanged: onAllowMultipleChanged),
      ]);
}
