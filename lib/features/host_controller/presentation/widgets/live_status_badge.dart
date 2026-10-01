import 'package:flutter/material.dart';

class LiveStatusBadge extends StatelessWidget {
  const LiveStatusBadge({super.key, required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Chip(label: Text(isActive ? 'Live' : 'Ended'));
  }
}
