import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mentimeter/core/themes/app_colors.dart';
import 'package:mentimeter/features/authentication/presentation/providers/auth_provider.dart';
import 'package:mentimeter/features/profile/presentation/widgets/widgets.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final _nameController = TextEditingController();
  String _avatar = ProfileAvatarPicker.avatars.first;
  bool _initialized = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).user;
    if (user == null) {
      return const Scaffold(
        backgroundColor: AppColors.paper,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!_initialized) {
      _nameController.text = user.displayName;
      _avatar = user.avatar;
      _initialized = true;
    }

    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => context.go('/'),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Your profile'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 36),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ProfileAvatarPicker(
                    selectedAvatar: _avatar,
                    onChanged: (avatar) => setState(() => _avatar = avatar),
                  ),
                  const SizedBox(height: 18),
                  ProfileInformationCard(
                    nameController: _nameController,
                    email: user.email,
                    accountId: user.id,
                    role: user.role,
                  ),
                  const SizedBox(height: 20),
                  SaveProfileButton(
                    nameController: _nameController,
                    avatar: _avatar,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
