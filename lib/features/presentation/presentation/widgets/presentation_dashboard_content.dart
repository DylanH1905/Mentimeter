import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'presentation_dashboard_filters.dart';
import 'presentation_dashboard_grid.dart';
import 'presentation_dashboard_heading.dart';
import 'presentation_dashboard_item.dart';
import 'presentation_dashboard_sidebar.dart';
import 'presentation_dashboard_top_bar.dart';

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
    PresentationDashboardItem(
      title: 'Customer research — Q3',
      description: 'A quick pulse check on our latest product direction.',
      folder: 'Research',
      category: 'Product',
      tags: ['Research', 'Product'],
      edited: 'Edited 2 hours ago',
      icon: Icons.insights_rounded,
      tint: Color(0xFFE5F0D9),
    ),
    PresentationDashboardItem(
      title: 'Weekly team sync',
      description: 'Updates, wins, and what we are focusing on next.',
      folder: 'Team',
      category: 'Team',
      tags: ['Team', 'Weekly'],
      edited: 'Edited yesterday',
      icon: Icons.groups_rounded,
      tint: Color(0xFFFFE8D9),
    ),
    PresentationDashboardItem(
      title: 'Brand workshop',
      description: 'A collaborative session to define how we show up.',
      folder: 'Workshops',
      category: 'Marketing',
      tags: ['Workshop', 'Brand'],
      edited: 'Edited Oct 16',
      icon: Icons.palette_outlined,
      tint: Color(0xFFE8E4F7),
    ),
    PresentationDashboardItem(
      title: 'New hire onboarding',
      description: 'Help new teammates get to know our tools and culture.',
      folder: 'Team',
      category: 'People',
      tags: ['Onboarding', 'Team'],
      edited: 'Edited Oct 12',
      icon: Icons.waving_hand_rounded,
      tint: Color(0xFFFFF0C9),
    ),
    PresentationDashboardItem(
      title: 'Product launch retro',
      description: 'Reflecting on the launch and capturing lessons learned.',
      folder: 'Research',
      category: 'Product',
      tags: ['Product', 'Retro'],
      edited: 'Edited Oct 9',
      icon: Icons.rocket_launch_rounded,
      tint: Color(0xFFDDF0EF),
    ),
  ];

  static const _folders = [
    'All presentations',
    'Team',
    'Research',
    'Workshops',
  ];
  static const _tags = ['Product', 'Team', 'Research', 'Workshop', 'Marketing'];

  List<PresentationDashboardItem> get _filtered {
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
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      floatingActionButton: compact
          ? FloatingActionButton.extended(
              onPressed: () => context.go('/presentations/new'),
              icon: const Icon(Icons.add_rounded),
              label: const Text('New presentation'),
              tooltip: 'Create new presentation',
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 900;
            final compact = constraints.maxWidth < 600;
            return Column(
              children: [
                PresentationDashboardTopBar(
                  compact: compact,
                  onBack: () => context.go('/'),
                ),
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
                                compact ? 112 : 48,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  PresentationDashboardHeading(
                                    compact: compact,
                                    onCreate: () =>
                                        context.go('/presentations/new'),
                                  ),
                                  const SizedBox(height: 28),
                                  PresentationDashboardFilters(
                                    searchController: _searchController,
                                    folders: _folders,
                                    tags: _tags,
                                    selectedFolder: _selectedFolder,
                                    selectedTag: _selectedTag,
                                    compact: compact,
                                    iconOnlyFilters: constraints.maxWidth < 380,
                                    showFolderMenu: !wide,
                                    onSearchChanged: (_) => setState(() {}),
                                    onFolderChanged: (folder) => setState(
                                      () => _selectedFolder = folder,
                                    ),
                                    onTagChanged: (tag) =>
                                        setState(() => _selectedTag = tag),
                                    onSort: () => _showNotReady('Sorting'),
                                  ),
                                  const SizedBox(height: 24),
                                  PresentationDashboardGrid(
                                    items: _filtered,
                                    columns: wide
                                        ? 3
                                        : constraints.maxWidth >= 600
                                        ? 2
                                        : 1,
                                    onOpen: (_) =>
                                        _showNotReady('Opening presentations'),
                                    onActions: (_) =>
                                        _showNotReady('Presentation actions'),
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

  Widget _folderSidebar() => PresentationDashboardSidebar(
    folders: _folders,
    tags: _tags,
    presentations: _presentations,
    selectedFolder: _selectedFolder,
    selectedTag: _selectedTag,
    onFolderSelected: (folder) => setState(() => _selectedFolder = folder),
    onTagSelected: (tag) => setState(() => _selectedTag = tag),
    onCreateFolder: () => _showNotReady('Folder creation'),
  );

  void _showNotReady(String feature) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text('$feature will be available soon.')));
}
