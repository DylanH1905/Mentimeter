import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/live_session_connection.dart';
import '../../../presentation/data/models/slide_model.dart';
import '../../../presentation/presentation/widgets/question_countdown.dart';
import '../providers/participant_provider.dart';

class ParticipantSessionPage extends ConsumerStatefulWidget {
  const ParticipantSessionPage({super.key});

  @override
  ConsumerState<ParticipantSessionPage> createState() =>
      _ParticipantSessionPageState();
}

class _ParticipantSessionPageState
    extends ConsumerState<ParticipantSessionPage> {
  late final LiveSessionConnection _liveConnection = LiveSessionConnection(
    onChanged: _refresh,
  );
  final _messageController = TextEditingController();
  int? _selectedSlideId;
  final Set<int> _selectedOptions = {};
  bool _sendingMessage = false;

  @override
  void initState() {
    super.initState();
    _refresh();
    final participant = ref.read(participantSessionProvider).participant;
    if (participant != null && participant.pin.isNotEmpty) {
      _liveConnection.connect(participant.pin);
    }
  }

  @override
  void dispose() {
    _liveConnection.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();
    if (message.isEmpty || _sendingMessage) return;
    setState(() => _sendingMessage = true);
    try {
      await ref.read(participantSessionProvider.notifier).sendMessage(message);
      _messageController.clear();
      await _refresh();
    } catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not send message: $error')),
        );
    } finally {
      if (mounted) setState(() => _sendingMessage = false);
    }
  }

  Future<void> _refresh() async {
    try {
      await ref.read(participantSessionProvider.notifier).refreshSession();
      final session = ref.read(participantSessionProvider).session;
      final status = (session?['status'] ?? session?['Status'] ?? '')
          .toString();
      if (status.toLowerCase() == 'ended') {
        await _liveConnection.disconnect();
      }
    } catch (_) {
      // Refresh errors are stored by the provider.
    }
  }

  @override
  Widget build(BuildContext context) {
    final participantState = ref.watch(participantSessionProvider);
    final session = participantState.session;
    final status = (session?['status'] ?? session?['Status'] ?? 'Waiting')
        .toString()
        .toLowerCase();
    final slideJson = session?['currentSlide'] ?? session?['CurrentSlide'];
    final slide = slideJson is Map<String, dynamic>
        ? SlideModel.fromJson(slideJson)
        : null;
    return Scaffold(
      appBar: AppBar(
        title: Text((session?['presentationName'] ?? 'Audience').toString()),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: session == null
                ? _loading(participantState.error)
                : switch (status) {
                    'ended' => _statusPanel(
                      Icons.flag_outlined,
                      'This session has ended.',
                    ),
                    'active' =>
                      slide == null
                          ? _statusPanel(
                              Icons.slideshow_outlined,
                              'Waiting for the next slide…',
                            )
                          : _activeSession(slide, session),
                    _ => _statusPanel(
                      Icons.hourglass_top,
                      'You’re in. Waiting for the host to start…',
                    ),
                  },
          ),
        ),
      ),
    );
  }

  Widget _loading(String? error) => Center(
    child: error == null
        ? const CircularProgressIndicator()
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Could not load this session.'),
              const SizedBox(height: 12),
              OutlinedButton(onPressed: _refresh, child: const Text('Retry')),
            ],
          ),
  );

  Widget _statusPanel(IconData icon, String message) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 56),
        const SizedBox(height: 16),
        Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ],
    ),
  );

  Widget _activeSession(SlideModel slide, Map<String, dynamic> session) {
    final rawMessages = session['messages'] ?? session['Messages'];
    final messages = rawMessages is List ? rawMessages : const [];
    return Column(
      children: [
        Expanded(child: _slideView(slide)),
        const SizedBox(height: 12),
        SizedBox(
          height: 190,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Column(
                children: [
                  Expanded(
                    child: messages.isEmpty
                        ? const Center(
                            child: Text('Chat with the host and audience'),
                          )
                        : ListView(
                            children: messages
                                .whereType<Map<String, dynamic>>()
                                .map(
                                  (message) => ListTile(
                                    dense: true,
                                    title: Text(
                                      (message['name'] ?? 'Participant')
                                          .toString(),
                                    ),
                                    subtitle: Text(
                                      (message['content'] ?? '').toString(),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _messageController,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _sendMessage(),
                          decoration: const InputDecoration(
                            hintText: 'Send a message',
                            isDense: true,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _sendingMessage ? null : _sendMessage,
                        icon: const Icon(Icons.send_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _slideView(SlideModel slide) => Card(
    child: Padding(
      padding: const EdgeInsets.all(36),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            slide.type.replaceAll('_', ' ').toUpperCase(),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 32),
          Text(
            slide.question,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          if ((slide.configuration['questionTimeSeconds'] as int? ?? 0) >
              0) ...[
            const SizedBox(height: 20),
            Center(
              child: QuestionCountdown(
                key: ValueKey(slide.id),
                durationInSeconds:
                    slide.configuration['questionTimeSeconds'] as int,
              ),
            ),
          ],
          const SizedBox(height: 24),
          if (slide.configuration['options'] is List)
            ...((slide.configuration['options'] as List).asMap().entries.map((
              entry,
            ) {
              final allowMultiple = slide.configuration['allowMultiple'] == true;
              final isSelected =
                  _selectedSlideId == slide.id &&
                  _selectedOptions.contains(entry.key);
              final imageUrls =
                  slide.configuration['optionImageUrls'] as List? ?? const [];
              final imageUrl = entry.key < imageUrls.length
                  ? imageUrls[entry.key]
                  : null;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      if (_selectedSlideId != slide.id) {
                        _selectedSlideId = slide.id;
                        _selectedOptions.clear();
                      }
                      if (allowMultiple) {
                        if (!_selectedOptions.add(entry.key)) {
                          _selectedOptions.remove(entry.key);
                        }
                      } else {
                        _selectedOptions
                          ..clear()
                          ..add(entry.key);
                      }
                    });
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : null,
                    backgroundColor: isSelected
                        ? Theme.of(context).colorScheme.primaryContainer
                        : null,
                    side: isSelected
                        ? BorderSide(color: Theme.of(context).colorScheme.primary)
                        : null,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        if (imageUrl is String && imageUrl.isNotEmpty) ...[
                          Image.network(
                            imageUrl,
                            height: 140,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) =>
                                const Icon(Icons.broken_image_outlined),
                          ),
                          const SizedBox(height: 8),
                        ],
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (isSelected) ...[
                              const Icon(Icons.check_circle, size: 18),
                              const SizedBox(width: 8),
                            ],
                            Flexible(
                              child: Text(
                                entry.value.toString(),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            })),
        ],
      ),
    ),
  );
}
