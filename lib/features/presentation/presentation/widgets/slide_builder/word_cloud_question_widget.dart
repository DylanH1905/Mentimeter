import 'package:flutter/material.dart';

import 'slide_builder_fields.dart';

class WordCloudQuestionWidget extends StatelessWidget {
  const WordCloudQuestionWidget({
    super.key,
    required this.maxResponses,
    required this.onMaxResponsesChanged,
  });
  final int maxResponses;
  final ValueChanged<int?> onMaxResponsesChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SlideBuilderFieldLabel('RESPONSE SETTINGS'),
      const SizedBox(height: 12),
      SlideBuilderToggleRow(
        icon: Icons.short_text,
        label: 'Limit each response to one word',
        value: true,
        onChanged: _ignore,
      ),
      const SizedBox(height: 8),
      Text(
        'Participants can submit multiple responses. Similar words are grouped in the cloud.',
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13, height: 1.45),
      ),
      const SizedBox(height: 15),
      const SlideBuilderFieldLabel('MAXIMUM RESPONSES PER PERSON'),
      const SizedBox(height: 8),
      DropdownButtonFormField<int>(
        initialValue: maxResponses,
        decoration: slideBuilderInputDecoration(context, 'Responses'),
        items: [1, 2, 3, 5, 10]
            .map((n) => DropdownMenuItem(value: n, child: Text('$n responses')))
            .toList(),
        onChanged: onMaxResponsesChanged,
      ),
    ],
  );

  void _ignore(bool _) {}
}
