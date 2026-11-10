import 'package:flutter/material.dart';

class MultipleChoiceConfig {
  const MultipleChoiceConfig({
    required this.options,
    required this.optionImageUrls,
    required this.correctOptions,
    required this.points,
    required this.allowMultiple,
    required this.awardSpeedBonus,
    required this.onChanged,
    required this.onOptionImageChanged,
    required this.onCorrectOptionChanged,
    required this.onPointsChanged,
    required this.onAllowMultipleChanged,
    required this.onAwardSpeedBonusChanged,
    required this.onAddOption,
    required this.onRemoveOption,
  });

  final List<TextEditingController> options;
  final List<String> optionImageUrls;
  final List<int> correctOptions;
  final int points;
  final bool allowMultiple;
  final bool awardSpeedBonus;
  final VoidCallback onChanged;
  final void Function(int index, String url) onOptionImageChanged;
  final ValueChanged<int> onCorrectOptionChanged;
  final ValueChanged<int> onPointsChanged;
  final ValueChanged<bool> onAllowMultipleChanged;
  final ValueChanged<bool> onAwardSpeedBonusChanged;
  final VoidCallback onAddOption;
  final ValueChanged<int> onRemoveOption;
}
