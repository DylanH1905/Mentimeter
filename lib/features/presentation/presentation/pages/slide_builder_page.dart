import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mentimeter/features/presentation/presentation/providers/slide_builder_provider.dart';

import '../../../host_controller/data/api/live_api.dart';
import '../../../host_controller/data/repositories/live_repository_impl.dart';
import '../../data/api/presentation_api.dart';

import '../widgets/slide_builder/slide_builder_editor.dart';
import '../widgets/slide_builder/slide_builder_preview_panel.dart';
import '../widgets/slide_builder/slide_builder_top_bar.dart';

class SlideBuilderPage extends ConsumerStatefulWidget {
  const SlideBuilderPage({
    super.key,
    this.presentationId,
    this.presentationName,
  });

  final String? presentationId;
  final String? presentationName;

  @override
  ConsumerState<SlideBuilderPage> createState() => _SlideBuilderPageState();
}

class _SlideBuilderPageState extends ConsumerState<SlideBuilderPage> {
  bool _showMobilePreview = false;
  bool _startingSession = false;
  bool _checkingSession = true;
  String? _activeSessionId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_preparePage());
      }
    });
  }

  Future<void> _preparePage() async {
    await _loadSessionState();
    if (!mounted || _activeSessionId != null) return;
    await ref
        .read(slideBuilderControllerProvider.notifier)
        .initialize(widget.presentationId);
    if (mounted) setState(() => _checkingSession = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_checkingSession) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    ref.watch(slideBuilderControllerProvider);
    final builder = ref.read(slideBuilderControllerProvider.notifier);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border(
              top: BorderSide(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
          ),
          child: SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: _startingSession || widget.presentationId == null
                  ? null
                  : _startSession,
              icon: _startingSession
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      _activeSessionId == null
                          ? Icons.play_arrow_rounded
                          : Icons.stop_rounded,
                    ),
              label: Text(
                _startingSession
                    ? 'Please wait…'
                    : (_activeSessionId == null
                          ? 'Start session'
                          : 'Stop session'),
              ),
              style: _activeSessionId == null
                  ? null
                  : FilledButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.error,
                    ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: builder.saveStatus == 'Loading slides'
            ? null
            : builder.addSlide,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add slide'),
        tooltip: 'Add slide',
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: SafeArea(
        child: Column(
          children: [
            SlideBuilderTopBar(
              presentationName:
                  widget.presentationName ?? 'Untitled presentation',
              saveStatus: builder.saveStatus,
              onDone: () {
                builder.storeCurrentSlide();
                unawaited(builder.saveCurrentSlide());
              },
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxWidth < 900;
                  return SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      compact ? 18 : 32,
                      compact ? 18 : 32,
                      compact ? 18 : 32,
                      compact ? 112 : 32,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1320),
                        child: compact
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _mobileModeSwitch(context),
                                  const SizedBox(height: 18),
                                  _showMobilePreview
                                      ? const SlideBuilderPreviewPanel(
                                          allSlides: true,
                                        )
                                      : const SlideBuilderEditor(compact: true),
                                ],
                              )
                            : Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(
                                    width: 390,
                                    child: SlideBuilderEditor(compact: false),
                                  ),
                                  const SizedBox(width: 32),
                                  const Expanded(
                                    child: SlideBuilderPreviewPanel(),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _startSession() async {
    final presentationId = widget.presentationId;
    if (presentationId == null || _startingSession) return;

    setState(() => _startingSession = true);
    try {
      final liveRepository = LiveRepositoryImpl(LiveApi());
      if (_activeSessionId != null) {
        await liveRepository.endSession(presentationId, _activeSessionId!);
        if (!mounted) return;
        _activeSessionId = null;
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Session stopped.')));
        return;
      }

      final builder = ref.read(slideBuilderControllerProvider.notifier);
      await builder.saveAllSlides();
      final session = await liveRepository.startSession(presentationId);
      if (!mounted) return;
      context.go(
        '/host/$presentationId/${session.id}',
        extra: widget.presentationName ?? 'Untitled presentation',
      );
      return;
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not start session: $error')),
      );
    } finally {
      if (mounted) setState(() => _startingSession = false);
    }
  }

  Future<void> _loadSessionState() async {
    final presentationId = widget.presentationId;
    if (presentationId == null) return;
    try {
      final presentation = await PresentationApi().fetchPresentation(
        presentationId,
      );
      if (mounted && presentation.hasActiveSession) {
        if (presentation.activeSessionId != null) {
          context.go(
            '/host/$presentationId/${presentation.activeSessionId}',
            extra: widget.presentationName ?? presentation.name,
          );
        }
        return;
      }
    } catch (_) {
      // Session status is supplemental; the slide editor remains usable if it fails.
    }
    if (mounted) setState(() => _checkingSession = false);
  }

  Widget _mobileModeSwitch(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
    ),
    child: Row(
      children: [
        _mobileModeButton(
          context,
          label: 'Build',
          icon: Icons.edit_outlined,
          selected: !_showMobilePreview,
          onTap: () => setState(() => _showMobilePreview = false),
        ),
        _mobileModeButton(
          context,
          label: 'Preview',
          icon: Icons.visibility_outlined,
          selected: _showMobilePreview,
          onTap: () => setState(() => _showMobilePreview = true),
        ),
      ],
    ),
  );

  Widget _mobileModeButton(
    BuildContext context, {
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) => Expanded(
    child: Material(
      color: selected
          ? Theme.of(context).colorScheme.primary
          : Colors.transparent,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        borderRadius: BorderRadius.circular(9),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 17,
                color: selected
                    ? Theme.of(context).colorScheme.onPrimary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 7),
              Text(
                label,
                style: TextStyle(
                  color: selected
                      ? Theme.of(context).colorScheme.onPrimary
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
