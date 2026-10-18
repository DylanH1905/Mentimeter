import 'package:flutter/material.dart';

import 'slide_builder_fields.dart';

class RatingScaleQuestionWidget extends StatelessWidget {
  const RatingScaleQuestionWidget({super.key, required this.minimum, required this.maximum, required this.style, required this.showLabels, required this.onMinimumChanged, required this.onMaximumChanged, required this.onStyleChanged, required this.onShowLabelsChanged});
  final int minimum;
  final int maximum;
  final String style;
  final bool showLabels;
  final ValueChanged<int> onMinimumChanged;
  final ValueChanged<int> onMaximumChanged;
  final ValueChanged<String?> onStyleChanged;
  final ValueChanged<bool> onShowLabelsChanged;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SlideBuilderFieldLabel('SCALE'), const SizedBox(height: 10),
        Row(children: [Expanded(child: _picker(context, 'From', minimum, onMinimumChanged)), const SizedBox(width: 12), Expanded(child: _picker(context, 'To', maximum, onMaximumChanged))]),
        const SizedBox(height: 15), const SlideBuilderFieldLabel('SCALE STYLE'), const SizedBox(height: 8),
        DropdownButtonFormField<String>(initialValue: style, decoration: slideBuilderInputDecoration(context, 'Style'), items: ['Numbers', 'Stars', 'Hearts'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), onChanged: onStyleChanged),
        const SizedBox(height: 12),
        SlideBuilderToggleRow(icon: Icons.label_outline, label: 'Show labels', value: showLabels, onChanged: onShowLabelsChanged),
        if (showLabels) const Padding(padding: EdgeInsets.only(top: 8), child: Row(children: [Expanded(child: TextField(decoration: InputDecoration(hintText: 'Low', isDense: true, border: OutlineInputBorder()))), SizedBox(width: 10), Expanded(child: TextField(decoration: InputDecoration(hintText: 'High', isDense: true, border: OutlineInputBorder()))) ])),
      ]);

  Widget _picker(BuildContext context, String label, int value, ValueChanged<int> onChanged) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)), const SizedBox(height: 6), DropdownButtonFormField<int>(initialValue: value, decoration: slideBuilderInputDecoration(context, label), items: List.generate(10, (i) => i + 1).map((n) => DropdownMenuItem(value: n, child: Text('$n'))).toList(), onChanged: (v) { if (v != null) onChanged(v); })]);
}
