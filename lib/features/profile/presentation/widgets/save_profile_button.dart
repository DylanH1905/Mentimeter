import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mentimeter/core/themes/app_colors.dart';
import 'package:mentimeter/features/authentication/data/models/auth_model.dart';
import 'package:mentimeter/features/authentication/presentation/providers/auth_provider.dart';
import 'package:mentimeter/features/profile/presentation/providers/profile_provider.dart';

class SaveProfileButton extends ConsumerWidget {
  const SaveProfileButton({
    required this.nameController,
    required this.avatar,
    super.key,
  });

  final TextEditingController nameController;
  final String avatar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileControllerProvider);
    return SizedBox(
      height: 52,
      child: FilledButton.icon(
        onPressed: profileState.isLoading ? null : () => _save(context, ref),
        icon: profileState.isLoading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.check_rounded),
        label: Text(profileState.isLoading ? 'Saving…' : 'Save changes'),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.green,
          foregroundColor: Colors.white,
        ),
      ),
    );
  }

  Future<void> _save(BuildContext context, WidgetRef ref) async {
    final user = ref.read(authControllerProvider).user;
    final name = nameController.text.trim();
    if (user == null || name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your name.')),
      );
      return;
    }

    final profile = AuthModel(
      id: user.id,
      email: user.email,
      displayName: name,
      role: user.role,
      avatar: avatar,
    );
    final saved = await ref.read(profileControllerProvider.notifier).submit(profile);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved
              ? 'Profile updated.'
              : (ref.read(profileControllerProvider).errorMessage ??
                  'Could not update profile.'),
        ),
      ),
    );
  }
}
