import 'package:flutter/material.dart';
import 'package:mentimeter/features/presentation/data/models/slide_model.dart';

/// Form control for selecting the question format of a slide.
class SlideBuilderType extends StatelessWidget {
  const SlideBuilderType({
    super.key,
    required this.selectedType,
    required this.onTypeChanged,
  });

  final SlideType selectedType;
  final ValueChanged<SlideType> onTypeChanged;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: SlideType.values.map((type) {
          final selected = selectedType == type;
          final colors = Theme.of(context).colorScheme;
          return ChoiceChip(
            avatar: Icon(
              type.icon,
              size: 17,
              color: selected ? colors.primary : colors.onSurfaceVariant,
            ),
            label: Text(type.title),
            selected: selected,
            onSelected: (_) => onTypeChanged(type),
            showCheckmark: false,
            labelStyle: TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? colors.onSecondaryContainer : colors.onSurfaceVariant,
            ),
            backgroundColor: colors.surface,
            selectedColor: colors.secondaryContainer,
            side: BorderSide(
              color: selected ? colors.primary : colors.outlineVariant,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(9),
            ),
          );
        }).toList(),
      );
}
