import 'package:flutter/material.dart';

class SlideBuilderFieldLabel extends StatelessWidget {
  const SlideBuilderFieldLabel(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Text(text, style: TextStyle(fontSize: 11, letterSpacing: .9, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurfaceVariant));
}

InputDecoration slideBuilderInputDecoration(BuildContext context, String hint) => InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide(color: Theme.of(context).colorScheme.outlineVariant)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide(color: Theme.of(context).colorScheme.outlineVariant)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 1.5)),
    );

class SlideBuilderToggleRow extends StatelessWidget {
  const SlideBuilderToggleRow({super.key, required this.icon, required this.label, required this.value, required this.onChanged});
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
        const SizedBox(width: 9),
        Expanded(child: Text(label, style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurface))),
        Switch.adaptive(value: value, activeColor: Theme.of(context).colorScheme.primary, onChanged: onChanged),
      ]);
}
