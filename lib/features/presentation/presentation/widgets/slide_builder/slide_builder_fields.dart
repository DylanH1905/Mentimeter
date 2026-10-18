import 'package:flutter/material.dart';

import '../../../../../core/themes/app_colors.dart';

class SlideBuilderFieldLabel extends StatelessWidget {
  const SlideBuilderFieldLabel(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Text(text, style: const TextStyle(fontSize: 11, letterSpacing: .9, fontWeight: FontWeight.w800, color: AppColors.muted));
}

InputDecoration slideBuilderInputDecoration(String hint) => InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: AppColors.field,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: const BorderSide(color: AppColors.fieldBorder)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: const BorderSide(color: AppColors.fieldBorder)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: const BorderSide(color: AppColors.green, width: 1.5)),
    );

class SlideBuilderToggleRow extends StatelessWidget {
  const SlideBuilderToggleRow({super.key, required this.icon, required this.label, required this.value, required this.onChanged});
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(icon, size: 18, color: AppColors.muted),
        const SizedBox(width: 9),
        Expanded(child: Text(label, style: const TextStyle(fontSize: 13, color: AppColors.ink))),
        Switch.adaptive(value: value, activeColor: AppColors.green, onChanged: onChanged),
      ]);
}
