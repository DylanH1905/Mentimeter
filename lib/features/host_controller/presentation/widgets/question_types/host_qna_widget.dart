import 'package:flutter/material.dart';

import '../../../../presentation/data/models/qna_question_model.dart';
import '../../../../presentation/presentation/widgets/qna_board_widget.dart';

class HostQnaWidget extends StatelessWidget {
  const HostQnaWidget({
    super.key,
    required this.questions,
    required this.onSetAnswered,
  });

  final List<QnaQuestionModel> questions;
  final void Function(int questionId, bool isAnswered) onSetAnswered;

  @override
  Widget build(BuildContext context) => QnaBoardWidget(
    questions: questions,
    isHost: true,
    onSetAnswered: onSetAnswered,
  );
}
