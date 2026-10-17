import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/login_provider.dart';

class LoginPasswordField extends ConsumerWidget {
  const LoginPasswordField({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextFormField(
      decoration: const InputDecoration(labelText: 'Password'),
      obscureText: true,
      textInputAction: TextInputAction.done,
      validator: _validatePassword,
      onChanged: (value) {
        ref.read(loginControllerProvider.notifier).setPassword(value);
      },
    );
  }

  String? _validatePassword(String? value) {
    if ((value ?? '').isEmpty) return 'Enter your password.';
    return null;
  }
}
