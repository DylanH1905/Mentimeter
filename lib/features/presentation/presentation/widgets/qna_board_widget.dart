import 'package:flutter/material.dart';

import '../../data/models/qna_question_model.dart';

enum QnaQuestionFilter { top, newest, answered }

class QnaBoardWidget extends StatefulWidget {
  const QnaBoardWidget({
    super.key,
    required this.questions,
    required this.isHost,
    this.questionController,
    this.isSubmitting = false,
    this.canAsk = true,
    this.canVote = true,
    this.votingQuestionIds = const {},
    this.onSubmitQuestion,
    this.onVote,
    this.onSetAnswered,
  });

  final List<QnaQuestionModel> questions;
  final bool isHost;
  final TextEditingController? questionController;
  final bool isSubmitting;
  final bool canAsk;
  final bool canVote;
  final Set<int> votingQuestionIds;
  final VoidCallback? onSubmitQuestion;
  final ValueChanged<int>? onVote;
  final void Function(int questionId, bool isAnswered)? onSetAnswered;

  @override
  State<QnaBoardWidget> createState() => _QnaBoardWidgetState();
}

class _QnaBoardWidgetState extends State<QnaBoardWidget> {
  QnaQuestionFilter _filter = QnaQuestionFilter.top;

  @override
  Widget build(BuildContext context) {
    final visibleQuestions = widget.questions
        .where((question) {
          return switch (_filter) {
            QnaQuestionFilter.top || QnaQuestionFilter.newest =>
              !question.isAnswered,
            QnaQuestionFilter.answered => question.isAnswered,
          };
        })
        .toList()
      ..sort((a, b) {
        return switch (_filter) {
          QnaQuestionFilter.top =>
            b.votesCount != a.votesCount
                ? b.votesCount.compareTo(a.votesCount)
                : b.createdAt.compareTo(a.createdAt),
          QnaQuestionFilter.newest => b.createdAt.compareTo(a.createdAt),
          QnaQuestionFilter.answered =>
            b.createdAt.compareTo(a.createdAt),
        };
      });

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!widget.isHost) ...[
          TextField(
            controller: widget.questionController,
            enabled: widget.canAsk && !widget.isSubmitting,
            maxLength: 1000,
            minLines: 1,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Ask a question',
              hintText: 'Type your question for the host',
              border: OutlineInputBorder(),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: !widget.canAsk || widget.isSubmitting
                  ? null
                  : widget.onSubmitQuestion,
              icon: widget.isSubmitting
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send_rounded),
              label: const Text('Send question'),
            ),
          ),
          const SizedBox(height: 12),
        ],
        Wrap(
          spacing: 8,
          children: [
            for (final filter in QnaQuestionFilter.values)
              ChoiceChip(
                label: Text(_filterLabel(filter)),
                selected: _filter == filter,
                onSelected: (_) => setState(() => _filter = filter),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (visibleQuestions.isEmpty)
          Padding(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: Text(
                _filter == QnaQuestionFilter.answered
                    ? 'No answered questions yet.'
                    : 'No questions yet. Be the first to ask.',
              ),
            ),
          )
        else if (widget.isHost)
          Flexible(
            fit: FlexFit.loose,
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: visibleQuestions.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) =>
                  _questionCard(context, visibleQuestions[index]),
            ),
          )
        else
          ...visibleQuestions.map(
            (question) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _questionCard(context, question),
            ),
          ),
      ],
    );
  }

  Widget _questionCard(BuildContext context, QnaQuestionModel question) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        title: Text(question.content),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(question.participantName),
        ),
        trailing: widget.isHost
            ? IconButton(
                tooltip: question.isAnswered
                    ? 'Mark as unanswered'
                    : 'Mark as answered',
                onPressed: () => widget.onSetAnswered?.call(
                  question.id,
                  !question.isAnswered,
                ),
                icon: Icon(
                  question.isAnswered
                      ? Icons.check_circle_rounded
                      : Icons.check_circle_outline_rounded,
                  color: question.isAnswered ? colors.primary : null,
                ),
              )
            : TextButton.icon(
                onPressed: question.isAnswered ||
                        !widget.canVote ||
                        widget.votingQuestionIds.contains(question.id)
                    ? null
                    : () => widget.onVote?.call(question.id),
                icon: Icon(
                  question.hasVoted
                      ? Icons.thumb_up_rounded
                      : Icons.thumb_up_outlined,
                  size: 18,
                ),
                label: Text('${question.votesCount}'),
              ),
      ),
    );
  }

  String _filterLabel(QnaQuestionFilter filter) => switch (filter) {
    QnaQuestionFilter.top => 'Top',
    QnaQuestionFilter.newest => 'New',
    QnaQuestionFilter.answered => 'Answered',
  };
}
