import 'package:flutter/material.dart';

import 'slide_builder_fields.dart';

class OpenEndedQuestionWidget extends StatelessWidget {
  const OpenEndedQuestionWidget({super.key, required this.answerLength, required this.onAnswerLengthChanged});
  final String answerLength;
  final ValueChanged<String?> onAnswerLengthChanged;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SlideBuilderFieldLabel('RESPONSE SETTINGS'), const SizedBox(height: 12),
        const SlideBuilderToggleRow(icon: Icons.short_text, label: 'Allow long answers', value: true, onChanged: _ignore),
        const SizedBox(height: 10),
        Text('Give participants room to explain their thinking in their own words.', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13, height: 1.45)),
        const SizedBox(height: 15),
        const SlideBuilderFieldLabel('ANSWER LENGTH'), const SizedBox(height: 8),
        DropdownButtonFormField<String>(initialValue: answerLength, decoration: slideBuilderInputDecoration(context, 'Answer length'), items: ['Short (up to 100 characters)', 'Medium (up to 250 characters)', 'Long (up to 500 characters)'].map((v) => DropdownMenuItem(value: v, child: Text(v, overflow: TextOverflow.ellipsis))).toList(), onChanged: onAnswerLengthChanged),
      ]);
}

void _ignore(bool _) {}
