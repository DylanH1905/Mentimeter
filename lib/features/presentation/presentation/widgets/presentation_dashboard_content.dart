import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/themes/app_colors.dart';

class PresentationDashboardContent extends StatefulWidget {
  const PresentationDashboardContent({super.key});

  @override
  State<PresentationDashboardContent> createState() =>
      _PresentationDashboardContentState();
}

class _PresentationDashboardContentState
    extends State<PresentationDashboardContent> {
  final _searchController = TextEditingController();
  String _selectedFolder = 'All presentations';
  String? _selectedTag;

  static const _presentations = [
    _PresentationItem(
      'Customer research — Q3',
      'A quick pulse check on our latest product direction.',
      'Research',
      'Product',
      ['Research', 'Product'],
      'Edited 2 hours ago',
      Icons.insights_rounded,
      Color(0xFFE5F0D9),
    ),
    _PresentationItem(
      'Weekly team sync',
      'Updates, wins, and what we are focusing on next.',
      'Team',
      'Team',
      ['Team', 'Weekly'],
      'Edited yesterday',
      Icons.groups_rounded,
      Color(0xFFFFE8D9),
    ),
    _PresentationItem(
      'Brand workshop',
      'A collaborative session to define how we show up.',
      'Workshops',
      'Marketing',
      ['Workshop', 'Brand'],
      'Edited Oct 16',
      Icons.palette_outlined,
      Color(0xFFE8E4F7),
    ),
    _PresentationItem(
      'New hire onboarding',
      'Help new teammates get to know our tools and culture.',
      'Team',
      'People',
      ['Onboarding', 'Team'],
      'Edited Oct 12',
      Icons.waving_hand_rounded,
      Color(0xFFFFF0C9),
    ),
    _PresentationItem(
      'Product launch retro',
      'Reflecting on the launch and capturing lessons learned.',
      'Research',
      'Product',
      ['Product', 'Retro'],
      'Edited Oct 9',
      Icons.rocket_launch_rounded,
      Color(0xFFDDF0EF),
    ),
  ];

  static const _folders = [
    'All presentations',
    'Team',
    'Research',
    'Workshops',
  ];
  static const _tags = ['Product', 'Team', 'Research', 'Workshop', 'Marketing'];

  List<_PresentationItem> get _filtered {
    final query = _searchController.text.trim().toLowerCase();
    return _presentations.where((item) {
      final matchesQuery =
          query.isEmpty ||
          item.title.toLowerCase().contains(query) ||
          item.description.toLowerCase().contains(query) ||
          item.tags.any((tag) => tag.toLowerCase().contains(query));
      final matchesFolder =
          _selectedFolder == 'All presentations' ||
          item.folder == _selectedFolder;
      final matchesTag =
          _selectedTag == null || item.tags.contains(_selectedTag);
      return matchesQuery && matchesFolder && matchesTag;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 900;
            return Column(
              children: [
                _topBar(context),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1240),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (wide) _folderSidebar(),
                          Expanded(
                            child: SingleChildScrollView(
                              padding: EdgeInsets.fromLTRB(
                                wide ? 44 : 20,
                                36,
                                wide ? 44 : 20,
                                48,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _heading(context),
                                  const SizedBox(height: 28),
                                  _searchAndFilters(wide),
                                  const SizedBox(height: 24),
                                  if (!wide) _mobileFolderFilter(),
                                  _presentationGrid(
                                    wide
                                        ? 3
                                        : constraints.maxWidth >= 600
                                        ? 2
                                        : 1,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context) => Container(
    height: 68,
    padding: const EdgeInsets.symmetric(horizontal: 24),
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(bottom: BorderSide(color: AppColors.border)),
    ),
    child: Row(
      children: [
        IconButton(
          tooltip: 'Back to home',
          onPressed: () => context.go('/'),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        const SizedBox(width: 8),
        const Text(
          'mentimeter',
          style: TextStyle(
            color: AppColors.ink,
            fontSize: 19,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(width: 10),
        const Text('/', style: TextStyle(color: AppColors.muted)),
        const SizedBox(width: 10),
        const Text(
          'My presentations',
          style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w600),
        ),
        const Spacer(),
        CircleAvatar(
          radius: 17,
          backgroundColor: AppColors.green.withValues(alpha: .12),
          child: const Icon(
            Icons.person_outline_rounded,
            size: 19,
            color: AppColors.green,
          ),
        ),
      ],
    ),
  );

  Widget _heading(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your workspace',
              style: TextStyle(
                color: AppColors.green,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: .5,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              'Presentations',
              style: TextStyle(
                color: AppColors.ink,
                fontSize: 32,
                fontWeight: FontWeight.w800,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              'Find and organize all your presentations in one place.',
              style: TextStyle(color: AppColors.muted, fontSize: 15),
            ),
          ],
        ),
      ),
      FilledButton.icon(
        onPressed: () => context.go('/presentations/new'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New presentation'),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.green,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    ],
  );

  Widget _folderSidebar() => Container(
    width: 230,
    height: double.infinity,
    padding: const EdgeInsets.fromLTRB(20, 34, 12, 20),
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(right: BorderSide(color: AppColors.border)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 10, bottom: 12),
          child: Text(
            'WORKSPACE',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
        ),
        for (final folder in _folders)
          _folderTile(
            folder,
            folder == 'All presentations'
                ? Icons.dashboard_outlined
                : Icons.folder_outlined,
          ),
        const SizedBox(height: 25),
        const Padding(
          padding: EdgeInsets.only(left: 10, bottom: 12),
          child: Text(
            'TAGS',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
        ),
        for (final tag in _tags) _tagTile(tag),
        const Spacer(),
        TextButton.icon(
          onPressed: () => _showNotReady('Folder creation'),
          icon: const Icon(Icons.create_new_folder_outlined, size: 18),
          label: const Text('Create folder'),
          style: TextButton.styleFrom(foregroundColor: AppColors.green),
        ),
      ],
    ),
  );

  Widget _folderTile(String folder, IconData icon) {
    final selected = _selectedFolder == folder;
    final count = folder == 'All presentations'
        ? _presentations.length
        : _presentations.where((p) => p.folder == folder).length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selected ? AppColors.paper : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => setState(() => _selectedFolder = folder),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: selected ? AppColors.green : AppColors.muted,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    folder,
                    style: TextStyle(
                      color: selected ? AppColors.ink : AppColors.muted,
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                Text(
                  '$count',
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tagTile(String tag) => InkWell(
    onTap: () =>
        setState(() => _selectedTag = _selectedTag == tag ? null : tag),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      child: Row(
        children: [
          Icon(
            Icons.sell_outlined,
            size: 16,
            color: _selectedTag == tag ? AppColors.green : AppColors.muted,
          ),
          const SizedBox(width: 10),
          Text(
            tag,
            style: TextStyle(
              color: _selectedTag == tag ? AppColors.green : AppColors.muted,
              fontSize: 13,
              fontWeight: _selectedTag == tag
                  ? FontWeight.w700
                  : FontWeight.w500,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _searchAndFilters(bool wide) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 48,
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.muted,
                  ),
                  hintText: 'Search presentations',
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.green),
                  ),
                ),
              ),
            ),
          ),
          if (!wide) ...[
            const SizedBox(width: 10),
            PopupMenuButton<String>(
              tooltip: 'Filter by folder',
              icon: const Icon(Icons.folder_open_outlined),
              onSelected: (value) => setState(() => _selectedFolder = value),
              itemBuilder: (_) => _folders
                  .map(
                    (folder) =>
                        PopupMenuItem(value: folder, child: Text(folder)),
                  )
                  .toList(),
            ),
          ],
          const SizedBox(width: 10),
          OutlinedButton.icon(
            onPressed: () => _showNotReady('Sorting'),
            icon: const Icon(Icons.swap_vert_rounded, size: 18),
            label: const Text('Recently edited'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.ink,
              backgroundColor: Colors.white,
              side: const BorderSide(color: AppColors.border),
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 14),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _filterChip('All tags', null),
          for (final tag in _tags) _filterChip(tag, tag),
        ],
      ),
    ],
  );

  Widget _mobileFolderFilter() => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Align(
      alignment: Alignment.centerLeft,
      child: Text(
        'Folder: $_selectedFolder',
        style: const TextStyle(color: AppColors.muted, fontSize: 13),
      ),
    ),
  );

  Widget _filterChip(String label, String? tag) {
    final active = _selectedTag == tag;
    return ChoiceChip(
      label: Text(label),
      selected: active,
      onSelected: (_) => setState(() => _selectedTag = tag),
      showCheckmark: false,
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
        color: active ? AppColors.green : AppColors.muted,
      ),
      backgroundColor: Colors.white,
      selectedColor: const Color(0xFFE5EDDF),
      side: BorderSide(
        color: active ? const Color(0xFFC7D7BF) : AppColors.border,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
    );
  }

  Widget _presentationGrid(int columns) {
    final items = _filtered;
    if (items.isEmpty)
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 58, horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.search_off_rounded,
              size: 34,
              color: AppColors.muted,
            ),
            const SizedBox(height: 12),
            const Text(
              'No presentations found',
              style: TextStyle(
                color: AppColors.ink,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Try a different search or clear your filters.',
              style: TextStyle(color: AppColors.muted),
            ),
          ],
        ),
      );
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 16.0;
        final width =
            (constraints.maxWidth - (columns - 1) * spacing) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final item in items)
              SizedBox(width: width, child: _presentationCard(item)),
          ],
        );
      },
    );
  }

  Widget _presentationCard(_PresentationItem item) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(15),
    child: InkWell(
      onTap: () => _showNotReady('Opening presentations'),
      borderRadius: BorderRadius.circular(15),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 132,
              width: double.infinity,
              decoration: BoxDecoration(
                color: item.tint,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(14),
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: 20,
                    top: 18,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .8),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Text(
                        item.category,
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  Center(
                    child: Icon(
                      item.icon,
                      size: 46,
                      color: AppColors.green.withValues(alpha: .72),
                    ),
                  ),
                  Positioned(
                    right: 10,
                    top: 8,
                    child: IconButton(
                      onPressed: () => _showNotReady('Presentation actions'),
                      icon: const Icon(Icons.more_horiz_rounded),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: .8),
                        foregroundColor: AppColors.ink,
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 13),
                  Wrap(
                    spacing: 6,
                    children: [
                      for (final tag in item.tags.take(2))
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.paper,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            tag,
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 13),
                  Row(
                    children: [
                      const Icon(
                        Icons.schedule_rounded,
                        size: 14,
                        color: AppColors.muted,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        item.edited,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 11,
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.person_outline_rounded,
                        size: 16,
                        color: AppColors.muted,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  void _showNotReady(String feature) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text('$feature will be available soon.')));
}

class _PresentationItem {
  const _PresentationItem(
    this.title,
    this.description,
    this.folder,
    this.category,
    this.tags,
    this.edited,
    this.icon,
    this.tint,
  );
  final String title;
  final String description;
  final String folder;
  final String category;
  final List<String> tags;
  final String edited;
  final IconData icon;
  final Color tint;
}
