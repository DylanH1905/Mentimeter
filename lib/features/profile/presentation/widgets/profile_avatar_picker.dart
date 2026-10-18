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
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          Text(selectedAvatar, style: const TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          const Text(
            'Choose an avatar',
            style: TextStyle(
              color: AppColors.ink,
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
                    selectedColor: AppColors.lime,
                    backgroundColor: AppColors.field,
                    side: BorderSide(
                      color: selectedAvatar == avatar
                          ? AppColors.green
                          : AppColors.border,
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

BoxDecoration _cardDecoration() => BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.border),
      boxShadow: const [
        BoxShadow(
          color: AppColors.shadow,
          blurRadius: 20,
          offset: Offset(0, 8),
        ),
      ],
    );
