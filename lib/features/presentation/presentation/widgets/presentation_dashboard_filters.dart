import 'package:flutter/material.dart';

class PresentationDashboardFilters extends StatelessWidget {
  const PresentationDashboardFilters({
    super.key,
    required this.searchController,
    required this.folders,
    required this.tags,
    required this.selectedFolder,
    required this.selectedTag,
    required this.compact,
    required this.iconOnlyFilters,
    required this.showFolderMenu,
    required this.onSearchChanged,
    required this.onFolderChanged,
    required this.onTagChanged,
    required this.onSort,
  });

  final TextEditingController searchController;
  final List<String> folders;
  final List<String> tags;
  final String selectedFolder;
  final String? selectedTag;
  final bool compact;
  final bool iconOnlyFilters;
  final bool showFolderMenu;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onFolderChanged;
  final ValueChanged<String?> onTagChanged;
  final VoidCallback onSort;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (compact) ...[
        SizedBox(height: 48, child: _searchField(context)),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _mobileFolderButton(context)),
            const SizedBox(width: 8),
            if (iconOnlyFilters)
              IconButton.filledTonal(
                tooltip: 'Sort presentations',
                onPressed: onSort,
                icon: const Icon(Icons.swap_vert_rounded),
                style: IconButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                  foregroundColor: Theme.of(context).colorScheme.onSurface,
                  side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              )
            else
              OutlinedButton.icon(
                onPressed: onSort,
                icon: const Icon(Icons.swap_vert_rounded, size: 18),
                label: const Text('Sort'),
                style: _outlinedButtonStyle(context),
              ),
          ],
        ),
      ] else
        Row(
          children: [
            Expanded(child: SizedBox(height: 48, child: _searchField(context))),
            if (showFolderMenu) ...[
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                tooltip: 'Filter by folder',
                icon: const Icon(Icons.folder_open_outlined),
                onSelected: onFolderChanged,
                itemBuilder: (_) => folders
                    .map(
                      (folder) =>
                          PopupMenuItem(value: folder, child: Text(folder)),
                    )
                    .toList(),
              ),
            ],
            const SizedBox(width: 10),
            OutlinedButton.icon(
              onPressed: onSort,
              icon: const Icon(Icons.swap_vert_rounded, size: 18),
              label: const Text('Recently edited'),
              style: _outlinedButtonStyle(context),
            ),
          ],
        ),
      const SizedBox(height: 14),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _filterChip(context, 'All tags', null),
          for (final tag in tags) _filterChip(context, tag, tag),
        ],
      ),
    ],
  );

  Widget _mobileFolderButton(BuildContext context) => PopupMenuButton<String>(
    tooltip: 'Filter by folder',
    onSelected: onFolderChanged,
    itemBuilder: (_) => folders
        .map((folder) => PopupMenuItem(value: folder, child: Text(folder)))
        .toList(),
    child: Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            Icons.folder_open_outlined,
            size: 18,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              selectedFolder,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 13),
            ),
          ),
          Icon(Icons.keyboard_arrow_down_rounded, color: Theme.of(context).colorScheme.onSurfaceVariant),
        ],
      ),
    ),
  );

  Widget _searchField(BuildContext context) => TextField(
    controller: searchController,
    onChanged: onSearchChanged,
    decoration: InputDecoration(
      prefixIcon: Icon(Icons.search_rounded, color: Theme.of(context).colorScheme.onSurfaceVariant),
      hintText: 'Search presentations',
      filled: true,
      fillColor: Theme.of(context).colorScheme.surface,
      contentPadding: const EdgeInsets.symmetric(vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Theme.of(context).colorScheme.primary),
      ),
    ),
  );

  Widget _filterChip(BuildContext context, String label, String? tag) {
    final colors = Theme.of(context).colorScheme;
    final active = selectedTag == tag;
    return ChoiceChip(
      label: Text(label),
      selected: active,
      onSelected: (_) => onTagChanged(tag),
      showCheckmark: false,
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
        color: active ? colors.onSecondaryContainer : colors.onSurfaceVariant,
      ),
      backgroundColor: colors.surface,
      selectedColor: colors.secondaryContainer,
      side: BorderSide(
        color: active ? colors.primary : colors.outlineVariant,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
    );
  }

  ButtonStyle _outlinedButtonStyle(BuildContext context) => OutlinedButton.styleFrom(
    foregroundColor: Theme.of(context).colorScheme.onSurface,
    backgroundColor: Theme.of(context).colorScheme.surface,
    side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  );
}
