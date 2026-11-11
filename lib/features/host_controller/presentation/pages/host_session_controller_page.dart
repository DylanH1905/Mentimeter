import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/configs/environment.dart';
import '../../../../core/widgets/reaction_overlay.dart';
import '../../../../core/utils/fullscreen_api.dart';
import '../../data/api/live_api.dart';
import '../../../../core/network/live_session_connection.dart';
import '../../domain/entities/live_entity.dart';
import '../../../presentation/data/models/slide_model.dart';
import '../widgets/host_active_slide_widget.dart';
import '../widgets/host_participant_list_widget.dart';

class HostSessionControllerPage extends StatefulWidget {
  const HostSessionControllerPage({
    super.key,
    required this.presentationId,
    this.presentationName,
    this.sessionId,
    this.pin,
  });

  final String presentationId;
  final String? presentationName;
  final String? sessionId;
  final String? pin;

  @override
  State<HostSessionControllerPage> createState() =>
      _HostSessionControllerPageState();
}

class _HostSessionControllerPageState extends State<HostSessionControllerPage> {
  final _api = LiveApi();
  LiveEntity? _session;
  Object? _error;
  bool _ending = false;
  bool _starting = false;
  bool _startingQuestion = false;
  bool _showChat = false;
  bool _isFullscreen = false;
  final Set<int> _revealedCorrectAnswerSlideIds = {};
  final _reactionOverlayKey = GlobalKey<ReactionOverlayState>();
  late final LiveSessionConnection _liveConnection = LiveSessionConnection(
    onChanged: _refresh,
    onReaction: (reaction) =>
        _reactionOverlayKey.currentState?.addReaction(reaction),
  );

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  @override
  void dispose() {
    if (_isFullscreen) {
      unawaited(_setFullscreen(false));
    }
    _liveConnection.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    try {
      final sessionId = widget.sessionId;
      final session = sessionId == null
          ? await _api.getCurrentSession(widget.presentationId)
          : await _api.getSession(widget.presentationId, sessionId);
      if (!mounted) return;
      setState(() {
        _session = session;
        _error = null;
      });
      if (session.status.toLowerCase() == 'ended') {
        if (_isFullscreen) {
          await _setFullscreen(false);
        }
        await _liveConnection.disconnect();
      } else if (session.pin != null) {
        await _liveConnection.connect(session.pin!);
      }
    } catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  Future<void> _endSession() async {
    final sessionId = widget.sessionId;
    if (sessionId == null || _ending) return;
    setState(() => _ending = true);
    try {
      await _api.endSession(widget.presentationId, sessionId);
      await _refresh();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not stop session: $error')));
    } finally {
      if (mounted) setState(() => _ending = false);
    }
  }

  List<SlideModel> get _slides {
    try {
      final decoded = jsonDecode(_session?.slidesSnapshotJson ?? '[]') as List;
      final slides =
          decoded
              .whereType<Map<String, dynamic>>()
              .map(SlideModel.fromJson)
              .toList()
            ..sort((a, b) => a.order.compareTo(b.order));
      return slides;
    } catch (_) {
      return const [];
    }
  }

  Future<void> _startPresentation() async {
    final sessionId = widget.sessionId;
    if (sessionId == null || _starting) return;
    setState(() => _starting = true);
    try {
      await _api.startPresentation(widget.presentationId, sessionId);
      await _refresh();
    } catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not start presentation: $error')),
        );
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  Future<void> _selectSlide(SlideModel slide) async {
    final sessionId = widget.sessionId;
    if (sessionId == null) return;
    try {
      await _api.setCurrentSlide(widget.presentationId, sessionId, slide.id);
      await _refresh();
    } catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not change slide: $error')),
        );
    }
  }

  Future<void> _startQuestion() async {
    final sessionId = widget.sessionId;
    if (sessionId == null || _startingQuestion) return;
    setState(() => _startingQuestion = true);
    try {
      await _api.startQuestion(widget.presentationId, sessionId);
      await _refresh();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not start question: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _startingQuestion = false);
    }
  }

  Future<void> _setQnaQuestionAnswered(int questionId, bool isAnswered) async {
    final sessionId = widget.sessionId;
    if (sessionId == null) return;
    try {
      await _api.setQnaQuestionAnswered(
        widget.presentationId,
        sessionId,
        questionId,
        isAnswered,
      );
      await _refresh();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update Q&A question: $error')),
        );
      }
    }
  }

  Future<void> _toggleFullscreen() => _setFullscreen(!_isFullscreen);

  Future<void> _setFullscreen(bool enabled) async {
    try {
      if (kIsWeb) {
        await setBrowserFullscreen(enabled);
      } else {
        await SystemChrome.setEnabledSystemUIMode(
          enabled ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
        );
      }
      if (mounted) setState(() => _isFullscreen = enabled);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not change fullscreen mode: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = _session?.status.toLowerCase();
    final ended = status == 'ended';
    final active = status == 'active';
    return Scaffold(
      appBar: active
          ? null
          : AppBar(
              title: Text(widget.presentationName ?? 'Live session'),
              leading: IconButton(
                tooltip: 'Presentations',
                onPressed: () => context.go('/presentations'),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              actions: [
                if (!ended && widget.sessionId != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: Center(
                      child: FilledButton.tonalIcon(
                        onPressed: _ending ? null : _endSession,
                        icon: _ending
                            ? const SizedBox.square(
                                dimension: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.stop_circle_outlined),
                        label: const Text('End session'),
                      ),
                    ),
                  ),
              ],
            ),
      body: _session == null
          ? Center(
              child: _error == null
                  ? const CircularProgressIndicator()
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Could not load the live session.'),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _refresh,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
            )
          : Stack(
              children: [
                Positioned.fill(
                  child: _sessionView(theme, status ?? 'waiting'),
                ),
                if (!ended)
                  Positioned.fill(
                    child: ReactionOverlay(
                      key: _reactionOverlayKey,
                      fromCorners: true,
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _sessionView(ThemeData theme, String status) {
    switch (status) {
      case 'ended':
        return _messagePanel(
          theme,
          icon: Icons.flag_circle_outlined,
          title: 'Session ended',
          subtitle: 'This live session has finished.',
          color: theme.colorScheme.onSurfaceVariant,
        );
      case 'active':
        return _activeSlide(theme);
      default:
        return _lobby(theme);
    }
  }

  Widget _lobby(ThemeData theme) => LayoutBuilder(
    builder: (context, constraints) {
      final compact = constraints.maxWidth < 760;
      final session = _session!;
      final pin = session.pin ?? widget.pin ?? '';
      final joinCard = Card(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.hourglass_top_rounded,
                size: 42,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 12),
              Text(
                'Waiting for the host to start',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              if (pin.isNotEmpty) ...[
                const SizedBox(height: 22),
                Text('JOIN WITH THIS PIN', style: theme.textTheme.labelLarge),
                const SizedBox(height: 6),
                SelectableText(
                  pin,
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 5,
                  ),
                ),
              ],
              if (widget.sessionId != null) ...[
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _starting ? null : _startPresentation,
                  icon: _starting
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.play_arrow_rounded),
                  label: const Text('Start presentation'),
                ),
              ],
            ],
          ),
        ),
      );
      final inviteCard = _participantInviteCard(theme, pin);
      final attendees = HostParticipantListWidget(
        participants: session.participants,
      );
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: compact
                ? ListView(
                    children: [
                      joinCard,
                      const SizedBox(height: 16),
                      inviteCard,
                      const SizedBox(height: 16),
                      attendees,
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: Column(
                          children: [
                            joinCard,
                            const SizedBox(height: 16),
                            inviteCard,
                          ],
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(flex: 2, child: attendees),
                    ],
                  ),
          ),
        ),
      );
    },
  );

  Widget _participantInviteCard(ThemeData theme, String pin) {
    if (pin.isEmpty) return const SizedBox.shrink();
    final link = _participantLink(pin);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text('Join as a participant', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            QrImageView(data: link, size: 180, backgroundColor: Colors.white),
            const SizedBox(height: 8),
            const Text('Scan the QR code to open participant setup.'),
            const SizedBox(height: 12),
            SelectableText(link, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: link));
                if (mounted)
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Participant link copied.')),
                  );
              },
              icon: const Icon(Icons.copy_rounded),
              label: const Text('Copy participant link'),
            ),
          ],
        ),
      ),
    );
  }

  String _participantLink(String pin) => Environment.instance.webBaseUri
      .replace(
        path: '/',
        queryParameters: const {},
        fragment: '/live/${Uri.encodeComponent(pin)}',
      )
      .toString();

  Future<void> _showJoinCode() async {
    final pin = _session?.pin ?? widget.pin ?? '';
    if (pin.isEmpty) return;
    final link = _participantLink(pin);
    final dialogWidth = (MediaQuery.sizeOf(context).width - 56)
        .clamp(200.0, 360.0)
        .toDouble();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        insetPadding: const EdgeInsets.all(20),
        child: SizedBox(
          width: dialogWidth,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Join this live session',
                    style: Theme.of(dialogContext).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: SizedBox.square(
                      dimension: 190,
                      child: QrImageView(
                        data: link,
                        size: 190,
                        backgroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'JOIN WITH THIS PIN',
                    textAlign: TextAlign.center,
                    style: Theme.of(dialogContext).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 4),
                  SelectableText(
                    pin,
                    textAlign: TextAlign.center,
                    style: Theme.of(dialogContext).textTheme.headlineMedium
                        ?.copyWith(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 5,
                        ),
                  ),
                  const SizedBox(height: 8),
                  SelectableText(link, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 8,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        child: const Text('Close'),
                      ),
                      FilledButton.icon(
                        onPressed: () async {
                          await Clipboard.setData(ClipboardData(text: pin));
                          if (!mounted) return;
                          Navigator.of(dialogContext).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Join PIN copied.')),
                          );
                        },
                        icon: const Icon(Icons.copy_rounded),
                        label: const Text('Copy PIN'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _activeSlide(ThemeData theme) {
    final slide = _session?.currentSlide;
    if (slide == null) {
      return _messagePanel(
        theme,
        icon: Icons.slideshow_outlined,
        title: 'Session is live',
        subtitle: 'The current slide will appear here when it is selected.',
        color: theme.colorScheme.primary,
      );
    }

    return HostActiveSlideWidget(
      slide: slide,
      slides: _slides,
      session: _session!,
      joinPin: _session?.pin ?? widget.pin,
      showChat: _showChat,
      startingQuestion: _startingQuestion,
      ending: _ending,
      isFullscreen: _isFullscreen,
      correctAnswerRevealed: _revealedCorrectAnswerSlideIds.contains(slide.id),
      onSelectSlide: _selectSlide,
      onStartQuestion: _startQuestion,
      onSetQnaAnswered: _setQnaQuestionAnswered,
      onToggleChat: () => setState(() => _showChat = !_showChat),
      onToggleFullscreen: _toggleFullscreen,
      onEndSession: _endSession,
      onShowJoinCode: _showJoinCode,
      onRevealCorrectAnswer: () {
        setState(() => _revealedCorrectAnswerSlideIds.add(slide.id));
      },
    );
  }

  Widget _messagePanel(
    ThemeData theme, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 64, color: color),
          const SizedBox(height: 18),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
          if (title == 'Session ended') ...[
            const SizedBox(height: 24),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.sessionId != null) ...[
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF426B4A),
                    ),
                    onPressed: () => context.go(
                      '/reports/sessions/${widget.sessionId}',
                      extra: widget.presentationName,
                    ),
                    icon: const Icon(Icons.analytics_rounded),
                    label: const Text('View Session Report'),
                  ),
                  const SizedBox(width: 12),
                ],
                OutlinedButton(
                  onPressed: () => context.go('/presentations'),
                  child: const Text('Back to presentations'),
                ),
              ],
            ),
          ],
        ],
      ),
    ),
  );
}
