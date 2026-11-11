import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/configs/environment.dart';
import '../../data/api/live_api.dart';
import '../../../../core/network/live_session_connection.dart';
import '../../domain/entities/live_entity.dart';
import '../../../presentation/data/models/slide_model.dart';
import '../../../presentation/presentation/widgets/question_countdown.dart';
import '../../../reports_analytics/presentation/widgets/report_bar_chart.dart';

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
  bool _showChat = true;
  late final LiveSessionConnection _liveConnection = LiveSessionConnection(
    onChanged: _refresh,
  );

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  @override
  void dispose() {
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = _session?.status.toLowerCase();
    final ended = status == 'ended';
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.presentationName ?? 'Live session'),
        leading: IconButton(
          tooltip: 'Presentations',
          onPressed: () => context.go('/presentations'),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        actions: [
          if (_session?.status.toLowerCase() == 'active')
            IconButton(
              tooltip: _showChat ? 'Hide chat panel' : 'Show chat panel',
              onPressed: () => setState(() => _showChat = !_showChat),
              icon: Icon(_showChat ? Icons.chat_rounded : Icons.chat_outlined),
            ),
          if (!ended && widget.sessionId != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: FilledButton.tonalIcon(
                  onPressed: _ending ? null : _endSession,
                  icon: _ending
                      ? const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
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
          : _sessionView(theme, status ?? 'waiting'),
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
      final attendees = _participantList(theme, session.participants);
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
    final link = Environment.instance.webBaseUri
        .replace(
          path: '/',
          queryParameters: const {},
          fragment: '/live/${Uri.encodeComponent(pin)}',
        )
        .toString();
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

  Widget _participantList(
    ThemeData theme,
    List<LiveParticipant> participants,
  ) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Participants', style: theme.textTheme.titleLarge),
              ),
              Chip(label: Text('${participants.length}')),
            ],
          ),
          const Divider(),
          if (participants.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: Text('Waiting for people to join…')),
            )
          else
            ...participants.map(
              (participant) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundImage:
                      participant.avatarUrl == null ||
                          !participant.avatarUrl!.startsWith('http')
                      ? null
                      : NetworkImage(participant.avatarUrl!),
                  child:
                      participant.avatarUrl != null &&
                          !participant.avatarUrl!.startsWith('http')
                      ? Text(participant.avatarUrl!)
                      : participant.avatarUrl == null
                      ? Text(
                          participant.nickname.isEmpty
                              ? '?'
                              : participant.nickname[0].toUpperCase(),
                        )
                      : null,
                ),
                title: Text(participant.nickname),
              ),
            ),
        ],
      ),
    ),
  );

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
    final slides = _slides;
    final currentIndex = slides.indexWhere((item) => item.id == slide.id);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    'Slide ${currentIndex < 0 ? 1 : currentIndex + 1} of ${slides.length}',
                    style: theme.textTheme.titleMedium,
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Previous slide',
                    onPressed: currentIndex > 0
                        ? () => _selectSlide(slides[currentIndex - 1])
                        : null,
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  IconButton(
                    tooltip: 'Next slide',
                    onPressed:
                        currentIndex >= 0 && currentIndex < slides.length - 1
                        ? () => _selectSlide(slides[currentIndex + 1])
                        : null,
                    icon: const Icon(Icons.arrow_forward_rounded),
                  ),
                ],
              ),
              if (slides.isNotEmpty) ...[
                const SizedBox(height: 8),
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: slides.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) => ChoiceChip(
                      label: Text('Slide ${index + 1}'),
                      selected: slides[index].id == slide.id,
                      onSelected: (_) => _selectSlide(slides[index]),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(40),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.circle,
                                    size: 12,
                                    color: theme.colorScheme.error,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'LIVE',
                                    style: theme.textTheme.labelLarge,
                                  ),
                                  const Spacer(),
                                  Text(
                                    slide.type
                                        .replaceAll('_', ' ')
                                        .toUpperCase(),
                                    style: theme.textTheme.labelLarge,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 42),
                              Text(
                                slide.question,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.headlineLarge,
                              ),
                              if ((slide.configuration['questionTimeSeconds']
                                          as int? ??
                                      0) >
                                  0) ...[
                                const SizedBox(height: 20),
                                Center(
                                  child: QuestionCountdown(
                                    key: ValueKey(slide.id),
                                    durationInSeconds:
                                        slide.configuration[
                                                'questionTimeSeconds']
                                            as int,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 32),
                              if (slide.type == 'word_cloud') ...[
                                Text(
                                  '${_session!.wordCloudWords.length} responses',
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.labelLarge,
                                ),
                                const SizedBox(height: 12),
                                Flexible(
                                  fit: FlexFit.loose,
                                  child: SingleChildScrollView(
                                    child: ReportWordCloud(
                                      words: _session!.wordCloudWords,
                                    ),
                                  ),
                                ),
                              ] else if (slide.configuration['options'] is List)
                                ...((slide.configuration['options'] as List)
                                    .asMap()
                                    .entries
                                    .map((entry) {
                                      final imageUrls =
                                          slide.configuration['optionImageUrls']
                                              as List? ??
                                          const [];
                                      final imageUrl =
                                          entry.key < imageUrls.length
                                          ? imageUrls[entry.key]
                                          : null;
                                      return Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 10,
                                        ),
                                        child: Card(
                                          child: ListTile(
                                            leading: CircleAvatar(
                                              child: Text('${entry.key + 1}'),
                                            ),
                                            title: Text(entry.value.toString()),
                                            subtitle:
                                                imageUrl is String &&
                                                    imageUrl.isNotEmpty
                                                ? Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                          top: 8,
                                                        ),
                                                    child: Image.network(
                                                      imageUrl,
                                                      height: 100,
                                                      fit: BoxFit.contain,
                                                      alignment:
                                                          Alignment.centerLeft,
                                                      errorBuilder: (_, _, _) =>
                                                          const Icon(
                                                            Icons
                                                                .broken_image_outlined,
                                                          ),
                                                    ),
                                                  )
                                                : null,
                                          ),
                                        ),
                                      );
                                    })),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (_showChat) ...[
                      const SizedBox(width: 16),
                      SizedBox(
                        width: 280,
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Chat', style: theme.textTheme.titleLarge),
                                const Divider(),
                                Expanded(
                                  child: _session!.messages.isEmpty
                                      ? const Center(
                                          child: Text('No messages yet.'),
                                        )
                                      : ListView(
                                          children: _session!.messages
                                              .map(
                                                (message) => ListTile(
                                                  contentPadding:
                                                      EdgeInsets.zero,
                                                  title: Text(message.name),
                                                  subtitle: Text(
                                                    message.content,
                                                  ),
                                                ),
                                              )
                                              .toList(),
                                        ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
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
