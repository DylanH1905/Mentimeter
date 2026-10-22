import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/presentation_entity.dart';
import '../providers/presentation_list_provider.dart';
import 'presentation_dashboard_filters.dart';
import 'presentation_dashboard_grid.dart';
import 'presentation_dashboard_heading.dart';
import 'presentation_dashboard_item.dart';
import 'presentation_dashboard_sidebar.dart';
import 'presentation_dashboard_top_bar.dart';
import 'quick_create_presentation_dialog.dart';
import '../../../host_controller/data/api/live_api.dart';
import '../../../host_controller/data/repositories/live_repository_impl.dart';
import '../../../host_controller/domain/entities/live_entity.dart';

class PresentationDashboardContent extends ConsumerStatefulWidget {
  const PresentationDashboardContent({super.key});

  @override
  ConsumerState<PresentationDashboardContent> createState() =>
      _PresentationDashboardContentState();
}

class _PresentationDashboardContentState
    extends ConsumerState<PresentationDashboardContent> {
  final _searchController = TextEditingController();
  String _selectedFolder = 'All presentations';
  String? _selectedTag;

  static const _folders = ['All presentations'];

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(presentationListControllerProvider.notifier).load(),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final listState = ref.watch(presentationListControllerProvider);
    final presentations = _toDashboardItems(listState.presentations);
    final filteredPresentations = _filterPresentations(presentations);
    final compact = MediaQuery.sizeOf(context).width < 600;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      floatingActionButton: compact
          ? FloatingActionButton.extended(
              onPressed: _showQuickCreate,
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
                          if (wide) _folderSidebar(presentations),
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
                                    onCreate: _showQuickCreate,
                                  ),
                                  const SizedBox(height: 28),
                                  PresentationDashboardFilters(
                                    searchController: _searchController,
                                    folders: _folders,
                                    tags: const [],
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
                                  if (listState.isLoading &&
                                      presentations.isEmpty)
                                    const Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 72,
                                      ),
                                      child: Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    )
                                  else if (listState.error != null &&
                                      presentations.isEmpty)
                                    _loadError(listState.error!)
                                  else
                                    PresentationDashboardGrid(
                                      items: filteredPresentations,
                                      columns: wide
                                          ? 3
                                          : constraints.maxWidth >= 600
                                          ? 2
                                          : 1,
                                      onOpen: (item) => context.push(
                                        '/presentations/${item.id}/slides',
                                        extra: item.title,
                                      ),
                                      onActions: (_) =>
                                          _showNotReady('Presentation actions'),
                                      onStart: _startSession,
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

  List<PresentationDashboardItem> _toDashboardItems(
    List<PresentationEntity> presentations,
  ) {
    const tints = [
      Color(0xFFE5F0D9),
      Color(0xFFFFE8D9),
      Color(0xFFE8E4F7),
      Color(0xFFFFF0C9),
      Color(0xFFDDF0EF),
    ];
    const icons = [
      Icons.slideshow_rounded,
      Icons.co_present_rounded,
      Icons.present_to_all_rounded,
      Icons.auto_awesome_motion_rounded,
      Icons.dashboard_customize_rounded,
    ];

    return [
      for (var index = 0; index < presentations.length; index++)
        PresentationDashboardItem(
          id: presentations[index].id,
          title: presentations[index].name,
          description: presentations[index].description,
          folder: 'All presentations',
          category: 'Presentation',
          tags: presentations[index].hasActiveSession ? const ['LIVE'] : const [],
          edited: _editedLabel(presentations[index]),
          icon: icons[index % icons.length],
          tint: tints[index % tints.length],
          hasActiveSession: presentations[index].hasActiveSession,
          activeSessionId: presentations[index].activeSessionId,
        ),
    ];
  }

  String _editedLabel(PresentationEntity presentation) {
    final date = presentation.updatedAt ?? presentation.createdAt;
    if (date == null) return 'Recently created';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return 'Updated ${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  List<PresentationDashboardItem> _filterPresentations(
    List<PresentationDashboardItem> presentations,
  ) {
    final query = _searchController.text.trim().toLowerCase();
    return presentations.where((item) {
      final matchesQuery =
          query.isEmpty ||
          item.title.toLowerCase().contains(query) ||
          item.description.toLowerCase().contains(query);
      final matchesFolder =
          _selectedFolder == 'All presentations' ||
          item.folder == _selectedFolder;
      final matchesTag =
          _selectedTag == null || item.tags.contains(_selectedTag);
      return matchesQuery && matchesFolder && matchesTag;
    }).toList();
  }

  Widget _folderSidebar(List<PresentationDashboardItem> presentations) =>
      PresentationDashboardSidebar(
        folders: _folders,
        tags: const [],
        presentations: presentations,
        selectedFolder: _selectedFolder,
        selectedTag: _selectedTag,
        onFolderSelected: (folder) => setState(() => _selectedFolder = folder),
        onTagSelected: (tag) => setState(() => _selectedTag = tag),
        onCreateFolder: () => _showNotReady('Folder creation'),
      );

  Widget _loadError(String error) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
    ),
    child: Column(
      children: [
        const Icon(Icons.cloud_off_rounded, size: 32),
        const SizedBox(height: 10),
        const Text('Could not load presentations.'),
        const SizedBox(height: 6),
        Text(
          error,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: () =>
              ref.read(presentationListControllerProvider.notifier).load(),
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Try again'),
        ),
      ],
    ),
  );

  Future<void> _showQuickCreate() async {
    final created = await showDialog<bool>(
      context: context,
      builder: (_) => const QuickCreatePresentationDialog(),
    );
    if (created == true && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Presentation created.')));
    }
  }

  Future<void> _startSession(PresentationDashboardItem item) async {
    try {
      final liveRepository = LiveRepositoryImpl(LiveApi());
      final LiveEntity session;
      if (item.hasActiveSession && item.activeSessionId != null) {
        await liveRepository.endSession(item.id, item.activeSessionId!);
        if (!mounted) return;
        await ref.read(presentationListControllerProvider.notifier).load();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Session stopped.')),
        );
        return;
      }

      session = await liveRepository.startSession(item.id);
      if (!mounted) return;
      await ref.read(presentationListControllerProvider.notifier).load();
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Session started'),
          content: Text(
            session.pin == null || session.pin!.isEmpty
                ? '“${item.title}” is now live.'
                : '“${item.title}” is now live. Participants can join with PIN ${session.pin}.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Done'),
            ),
          ],
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not start session: $error')),
      );
    }
  }

  void _showNotReady(String feature) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text('$feature will be available soon.')));
}
