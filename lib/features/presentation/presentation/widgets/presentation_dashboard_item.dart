import 'package:flutter/material.dart';

class PresentationDashboardItem {
  const PresentationDashboardItem({
    required this.id,
    required this.title,
    required this.description,
    required this.folder,
    required this.category,
    required this.tags,
    required this.edited,
    required this.icon,
    required this.tint,
    this.hasActiveSession = false,
    this.activeSessionId,
  });

  final String id;
  final String title;
  final String description;
  final String folder;
  final String category;
  final List<String> tags;
  final String edited;
  final IconData icon;
  final Color tint;
  final bool hasActiveSession;
  final String? activeSessionId;
}
