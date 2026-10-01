import 'package:flutter/material.dart';

import '../../domain/entities/presentation_entity.dart';

class PresentationCard extends StatelessWidget {
  const PresentationCard({super.key, required this.presentation, this.onTap});

  final PresentationEntity presentation;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(presentation.name),
        subtitle: Text(presentation.description),
        onTap: onTap,
      ),
    );
  }
}
