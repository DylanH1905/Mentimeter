import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'presentation_dashboard_item.dart';

class PresentationDashboardSidebar extends StatelessWidget {
  const PresentationDashboardSidebar({
    super.key,
    required this.folders,
    required this.tags,
    required this.presentations,
    required this.selectedFolder,
    required this.selectedTag,
    required this.onFolderSelected,
    required this.onTagSelected,
    required this.onCreateFolder,
  });

  final List<String> folders;
  final List<String> tags;
  final List<PresentationDashboardItem> presentations;
  final String selectedFolder;
  final String? selectedTag;
  final ValueChanged<String> onFolderSelected;
  final ValueChanged<String?> onTagSelected;
  final VoidCallback onCreateFolder;

  @override
  Widget build(BuildContext context) => Container(
    width: 230,
    height: double.infinity,
    padding: const EdgeInsets.fromLTRB(20, 34, 12, 20),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      border: Border(right: BorderSide(color: Theme.of(context).colorScheme.outlineVariant)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SidebarLabel('WORKSPACE'),
        for (final folder in folders) _folderTile(context, folder),
        const SizedBox(height: 20),
        const _SidebarLabel('INSIGHTS'),
        _navTile(
          context,
          icon: Icons.analytics_outlined,
          label: 'Reports & History',
          onTap: () => context.push('/reports'),
        ),
        const SizedBox(height: 20),
        const _SidebarLabel('TAGS'),
        for (final tag in tags) _tagTile(context, tag),
        const Spacer(),
        TextButton.icon(
          onPressed: onCreateFolder,
          icon: const Icon(Icons.create_new_folder_outlined, size: 18),
          label: const Text('Create folder'),
          style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.primary),
        ),
      ],
    ),
  );

  Widget _navTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
            child: Row(
              children: [
                Icon(icon, size: 18, color: colors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(Icons.arrow_forward_ios_rounded, size: 12, color: colors.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _folderTile(BuildContext context, String folder) {
    final colors = Theme.of(context).colorScheme;
    final selected = selectedFolder == folder;
    final count = folder == 'All presentations'
        ? presentations.length
        : presentations.where((item) => item.folder == folder).length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selected ? colors.secondaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => onFolderSelected(folder),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
            child: Row(
              children: [
                Icon(
                  folder == 'All presentations'
                      ? Icons.dashboard_outlined
                      : Icons.folder_outlined,
                  size: 18,
                  color: selected ? colors.primary : colors.onSurfaceVariant,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    folder,
                    style: TextStyle(
                      color: selected ? colors.onSurface : colors.onSurfaceVariant,
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                Text(
                  '$count',
                  style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tagTile(BuildContext context, String tag) => InkWell(
    onTap: () => onTagSelected(selectedTag == tag ? null : tag),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      child: Row(
        children: [
          Icon(
            Icons.sell_outlined,
            size: 16,
          color: selectedTag == tag ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 10),
          Text(
            tag,
            style: TextStyle(
              color: selectedTag == tag ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 13,
              fontWeight: selectedTag == tag
                  ? FontWeight.w700
                  : FontWeight.w500,
            ),
          ),
        ],
      ),
    ),
  );
}

class _SidebarLabel extends StatelessWidget {
  const _SidebarLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 10, bottom: 12),
    child: Text(
      label,
      style: TextStyle(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 1,
      ),
    ),
  );
}
