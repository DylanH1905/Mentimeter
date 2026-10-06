import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/register_provider.dart';

class NameField extends ConsumerWidget {
  const NameField({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextFormField(
      decoration: const InputDecoration(labelText: 'Name'),
      textInputAction: TextInputAction.next,
      validator: _validateName,
      onChanged: (value) {
        ref.read(registerControllerProvider.notifier).setName(value);
      },
    );
  }

  String? _validateName(String? value) {
    if ((value ?? '').trim().length < 2) return 'Enter at least 2 characters.';
    return null;
  }
}