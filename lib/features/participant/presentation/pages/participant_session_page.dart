import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

import '../../../../core/network/live_session_connection.dart';
import '../../../../core/widgets/reaction_overlay.dart';
import '../../../presentation/data/models/slide_model.dart';
import '../../../presentation/data/models/qna_question_model.dart';
import '../../../presentation/presentation/widgets/question_countdown.dart';
import '../../../presentation/presentation/widgets/qna_board_widget.dart';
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
  final _qnaQuestionController = TextEditingController();
  final _reactionOverlayKey = GlobalKey<ReactionOverlayState>();
  final List<TextEditingController> _wordResponseControllers = List.generate(
    10,
    (_) => TextEditingController(),
  );
  int? _selectedSlideId;
  int? _wordResponseSlideId;
  final Set<int> _selectedOptions = {};
  final Set<int> _votingQuestionIds = {};
  bool _sendingMessage = false;
  bool _submittingAnswer = false;
  bool _submittingQnaQuestion = false;
  int? _expiredSlideId;
  int? _submittedSlideId;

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
    _qnaQuestionController.dispose();
    for (final controller in _wordResponseControllers) {
      controller.dispose();
    }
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
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not send message: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _sendingMessage = false);
    }
  }

  void _sendReaction(String reaction) {
    _reactionOverlayKey.currentState?.addReaction(reaction);
    unawaited(_submitReaction(reaction));
  }

  Future<void> _submitReaction(String reaction) async {
    try {
      await ref
          .read(participantSessionProvider.notifier)
          .sendReaction(reaction);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not send reaction: $error')),
        );
      }
    }
  }

  Future<void> _submitAnswer(SlideModel slide) async {
    final isWordCloud = slide.type == 'word_cloud';
    final words = isWordCloud ? _wordCloudResponses(slide) : const <String>[];
    final hasAnswer = isWordCloud
        ? words.isNotEmpty
        : _selectedOptions.isNotEmpty;
    if (_submittingAnswer ||
        _submittedSlideId == slide.id ||
        (!isWordCloud && _selectedSlideId != slide.id) ||
        !hasAnswer) {
      return;
    }

    setState(() => _submittingAnswer = true);
    try {
      await ref
          .read(participantSessionProvider.notifier)
          .submitAnswer(
            slide.id,
            _selectedOptions.toList()..sort(),
            words: words,
          );
      if (mounted) setState(() => _submittedSlideId = slide.id);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not submit answer: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _submittingAnswer = false);
    }
  }

  Future<void> _submitQnaQuestion() async {
    final question = _qnaQuestionController.text.trim();
    if (question.isEmpty || _submittingQnaQuestion) return;
    setState(() => _submittingQnaQuestion = true);
    try {
      await ref
          .read(participantSessionProvider.notifier)
          .submitQnaQuestion(question);
      _qnaQuestionController.clear();
      await _refresh();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not send question: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _submittingQnaQuestion = false);
    }
  }

  Future<void> _toggleQnaVote(int questionId) async {
    if (_votingQuestionIds.contains(questionId)) return;
    setState(() => _votingQuestionIds.add(questionId));
    try {
      await ref
          .read(participantSessionProvider.notifier)
          .toggleQnaVote(questionId);
      await _refresh();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not vote for question: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _votingQuestionIds.remove(questionId));
    }
  }

  void _onQuestionExpired(SlideModel slide) {
    if (!mounted || _expiredSlideId == slide.id) return;
    setState(() => _expiredSlideId = slide.id);
    if (slide.type == 'word_cloud'
        ? _wordCloudResponses(slide).isNotEmpty
        : _selectedSlideId == slide.id && _selectedOptions.isNotEmpty) {
      _submitAnswer(slide);
    }
  }

  List<String> _wordCloudResponses(SlideModel slide) {
    final responseLimit =
        (slide.configuration['maxWordResponses'] as num?)?.toInt() ?? 3;
    return _wordResponseControllers
        .take(responseLimit.clamp(1, _wordResponseControllers.length).toInt())
        .map((controller) => controller.text.trim())
        .where((word) => word.isNotEmpty)
        .toList();
  }

  Future<void> _refresh() async {
    try {
      await ref.read(participantSessionProvider.notifier).refreshSession();
      final session = ref.read(participantSessionProvider).session;
      final slideJson = session?['currentSlide'] ?? session?['CurrentSlide'];
      final slideId = slideJson is Map<String, dynamic>
          ? (slideJson['id'] ?? slideJson['Id']) as int?
          : null;
      if (slideId != _wordResponseSlideId) {
        _wordResponseSlideId = slideId;
        for (final controller in _wordResponseControllers) {
          controller.clear();
        }
      }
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
    final isAcceptingAnswers =
        (session?['isAcceptingAnswers'] ?? session?['IsAcceptingAnswers'])
            as bool? ??
        true;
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
                          : _hasQuestionTimer(slide) && !isAcceptingAnswers
                          ? _statusPanel(
                              Icons.hourglass_top_rounded,
                              'The host will start the question soon…',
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

  bool _hasQuestionTimer(SlideModel slide) =>
      slide.type != 'luckydraw' &&
      ((slide.configuration['questionTimeSeconds'] as num?)?.toInt() ?? 0) > 0;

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
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(child: _slideView(slide, session)),
              Positioned.fill(
                child: ReactionOverlay(
                  key: _reactionOverlayKey,
                  fromCorners: false,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 4,
          children: [
            for (final entry in ReactionOverlayState.reactionAssets.entries)
              IconButton(
                tooltip: entry.key[0].toUpperCase() + entry.key.substring(1),
                onPressed: () => _sendReaction(entry.key),
                icon: Image.asset(entry.value, width: 30, height: 30),
              ),
          ],
        ),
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

  Widget _slideView(SlideModel slide, Map<String, dynamic> session) {
    final questionTimeSeconds =
        (slide.configuration['questionTimeSeconds'] as num?)?.toInt() ?? 0;
    final backgroundImage = slide.configuration['backgroundImage'] as String?;
    final options = slide.configuration['options'];
    final hasOptions = options is List && options.isNotEmpty;
    final isExpired = _expiredSlideId == slide.id;
    final isSubmitted = _submittedSlideId == slide.id;
    final isWordCloud = slide.type == 'word_cloud';
    final isOpenEnded = slide.type == 'open_ended';
    final isRanking = slide.type == 'ranking';
    final isLuckydraw = slide.type == 'luckydraw';
    final responseLimit =
        (slide.configuration['maxWordResponses'] as num?)?.toInt() ?? 3;
    final visibleWordResponseCount = responseLimit
        .clamp(1, _wordResponseControllers.length)
        .toInt();
    final wordCloudResponses = _wordCloudResponses(slide);
    final hasSelection =
        _selectedSlideId == slide.id && _selectedOptions.isNotEmpty;
    final canInteractWithQna =
        !isExpired &&
        (session['isAcceptingAnswers'] ?? session['IsAcceptingAnswers'] ?? true)
            as bool;

    return Card(
      clipBehavior: Clip.antiAlias,
      color: backgroundImage == null ? null : Colors.transparent,
      child: Container(
        decoration: backgroundImage == null
            ? null
            : BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(backgroundImage),
                  fit: BoxFit.cover,
                ),
              ),
        child: ColoredBox(
          color: backgroundImage == null
              ? Colors.transparent
              : Colors.white.withValues(alpha: .82),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  slide.type == 'open_ended'
                      ? 'Q&A'
                      : slide.type.replaceAll('_', ' ').toUpperCase(),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 32),
                Text(
                  slide.question,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                if (questionTimeSeconds > 0 && !isLuckydraw) ...[
                  const SizedBox(height: 20),
                  Center(
                    child: QuestionCountdown(
                      key: ValueKey(slide.id),
                      durationInSeconds: questionTimeSeconds,
                      onCompleted: () => _onQuestionExpired(slide),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                if (isRanking) ...[
                  _participantLeaderboard(session),
                ] else if (isLuckydraw) ...[
                  const Center(
                    child: Text(
                      'The host will draw one winner from everyone in this live session.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ] else if (isOpenEnded) ...[
                  _audienceQnaBoard(session, canInteractWithQna),
                ] else if (isWordCloud) ...[
                  Text(
                    'Enter up to $visibleWordResponseCount words',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  for (
                    var index = 0;
                    index < visibleWordResponseCount;
                    index++
                  ) ...[
                    TextField(
                      controller: _wordResponseControllers[index],
                      enabled: !_submittingAnswer && !isSubmitted && !isExpired,
                      maxLength: 100,
                      onChanged: (_) => setState(() {}),
                      inputFormatters: [
                        FilteringTextInputFormatter.deny(RegExp(r'\s')),
                      ],
                      textInputAction: index == visibleWordResponseCount - 1
                          ? TextInputAction.done
                          : TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: 'Word ${index + 1}',
                        hintText: 'Enter one word',
                        border: const OutlineInputBorder(),
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  const SizedBox(height: 8),
                  if (isSubmitted)
                    const Center(child: Text('Your answer has been submitted.'))
                  else
                    Align(
                      alignment: Alignment.center,
                      child: ElevatedButton.icon(
                        onPressed:
                            wordCloudResponses.isNotEmpty && !_submittingAnswer
                            ? () => _submitAnswer(slide)
                            : null,
                        icon: _submittingAnswer
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.send_rounded),
                        label: const Text('Submit answer'),
                      ),
                    ),
                  if (isExpired && wordCloudResponses.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Center(
                        child: Text('Time is up. No answer was entered.'),
                      ),
                    ),
                ] else if (hasOptions) ...[
                  ...(options.asMap().entries.map((entry) {
                    final allowMultiple =
                        slide.configuration['allowMultiple'] == true;
                    final isSelected =
                        _selectedSlideId == slide.id &&
                        _selectedOptions.contains(entry.key);
                    final imageUrls =
                        slide.configuration['optionImageUrls'] as List? ??
                        const [];
                    final imageUrl = entry.key < imageUrls.length
                        ? imageUrls[entry.key]
                        : null;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: OutlinedButton(
                        onPressed: _submittingAnswer || isSubmitted || isExpired
                            ? null
                            : () {
                                setState(() {
                                  if (_selectedSlideId != slide.id) {
                                    _selectedSlideId = slide.id;
                                    _selectedOptions.clear();
                                    _expiredSlideId = null;
                                    _submittedSlideId = null;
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
                              ? BorderSide(
                                  color: Theme.of(context).colorScheme.primary,
                                )
                              : null,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (isSelected) ...[
                                const Icon(Icons.check_circle, size: 18),
                                const SizedBox(width: 8),
                              ],
                              if (imageUrl is String &&
                                  imageUrl.isNotEmpty) ...[
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(5),
                                  child: Image.network(
                                    imageUrl,
                                    width: 32,
                                    height: 32,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => const Icon(
                                      Icons.broken_image_outlined,
                                      color: Colors.white54,
                                      size: 20,
                                    ),
                                  ),
                                ),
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
                        ),
                      ),
                    );
                  })),
                  const SizedBox(height: 8),
                  if (isSubmitted)
                    const Center(child: Text('Your answer has been submitted.'))
                  else
                    Align(
                      alignment: Alignment.center,
                      child: ElevatedButton.icon(
                        onPressed: hasSelection && !_submittingAnswer
                            ? () => _submitAnswer(slide)
                            : null,
                        icon: _submittingAnswer
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.send_rounded),
                        label: Text(
                          isExpired ? 'Retry submit' : 'Submit answer',
                        ),
                      ),
                    ),
                  if (isExpired && !hasSelection)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Center(
                        child: Text('Time is up. No answer was selected.'),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _audienceQnaBoard(Map<String, dynamic> session, bool canAsk) {
    final rawQuestions =
        session['qnaQuestions'] ?? session['QnaQuestions'] ?? const [];
    final questions = rawQuestions is List
        ? rawQuestions
              .whereType<Map<String, dynamic>>()
              .map(QnaQuestionModel.fromJson)
              .toList()
        : <QnaQuestionModel>[];

    return QnaBoardWidget(
      questions: questions,
      isHost: false,
      questionController: _qnaQuestionController,
      isSubmitting: _submittingQnaQuestion,
      canAsk: canAsk,
      canVote: canAsk,
      votingQuestionIds: _votingQuestionIds,
      onSubmitQuestion: _submitQnaQuestion,
      onVote: _toggleQnaVote,
    );
  }

  Widget _participantLeaderboard(Map<String, dynamic> session) {
    final rawLeaderboard =
        session['leaderboard'] ?? session['Leaderboard'] ?? const [];
    final leaderboard = rawLeaderboard is List
        ? rawLeaderboard.whereType<Map<String, dynamic>>().toList()
        : <Map<String, dynamic>>[];

    if (leaderboard.isEmpty) {
      return const Center(child: Text('No scores yet.'));
    }

    return Column(
      children: [
        for (var index = 0; index < leaderboard.length; index++)
          Card(
            child: ListTile(
              leading: CircleAvatar(child: Text('${index + 1}')),
              title: Text(
                (leaderboard[index]['nickname'] ??
                        leaderboard[index]['Nickname'] ??
                        'Participant')
                    .toString(),
              ),
              trailing: Text(
                '${leaderboard[index]['score'] ?? leaderboard[index]['Score'] ?? 0} pts',
              ),
            ),
          ),
      ],
    );
  }
}
