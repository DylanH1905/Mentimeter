import 'package:flutter/material.dart';

import 'package:mentimeter/core/themes/app_colors.dart';

class ProfileAvatarPicker extends StatelessWidget {
  const ProfileAvatarPicker({
    required this.selectedAvatar,
    required this.onChanged,
    super.key,
  });

  static const avatars = ['🙂', '😎', '🦊', '🐼', '🐸', '🐯', '🐨', '🦄'];

  final String selectedAvatar;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _cardDecoration(context),
      child: Column(
        children: [
          Text(selectedAvatar, style: const TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text(
            'Choose an avatar',
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: avatars
                .map(
                  (avatar) => ChoiceChip(
                    label: Text(avatar, style: const TextStyle(fontSize: 24)),
                    selected: selectedAvatar == avatar,
                    onSelected: (_) => onChanged(avatar),
                    selectedColor: colors.primaryContainer,
                    backgroundColor: colors.surfaceContainerHighest,
                    side: BorderSide(
                      color: selectedAvatar == avatar
                          ? colors.primary
                          : colors.outlineVariant,
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

BoxDecoration _cardDecoration(BuildContext context) => BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      boxShadow: [
        BoxShadow(
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.transparent
              : AppColors.shadow,
          blurRadius: 20,
          offset: Offset(0, 8),
        ),
      ],
    );
