import 'package:flutter/material.dart';

import '../../../presentation/data/models/slide_model.dart';

class HostModeratorControls extends StatelessWidget {
  const HostModeratorControls({
    super.key,
    required this.slides,
    required this.currentIndex,
    required this.startingQuestion,
    required this.canStartQuestion,
    required this.canRevealCorrectAnswer,
    required this.correctAnswerRevealed,
    required this.ending,
    required this.hasJoinCode,
    required this.expandedPreview,
    required this.livePreview,
    required this.onSelectSlide,
    required this.onStartQuestion,
    required this.onRevealCorrectAnswer,
    required this.onEndSession,
    required this.onShowJoinCode,
  });

  final List<SlideModel> slides;
  final int currentIndex;
  final bool startingQuestion;
  final bool canStartQuestion;
  final bool canRevealCorrectAnswer;
  final bool correctAnswerRevealed;
  final bool ending;
  final bool hasJoinCode;
  final bool expandedPreview;
  final Widget livePreview;
  final ValueChanged<SlideModel> onSelectSlide;
  final VoidCallback onStartQuestion;
  final VoidCallback onRevealCorrectAnswer;
  final VoidCallback onEndSession;
  final VoidCallback onShowJoinCode;

  @override
  Widget build(BuildContext context) {
    final previousEnabled = currentIndex > 0;
    final nextEnabled = currentIndex >= 0 && currentIndex < slides.length - 1;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        child: Column(
          children: [
            Row(
              children: [
                if (hasJoinCode)
                  OutlinedButton.icon(
                    onPressed: onShowJoinCode,
                    icon: const Icon(Icons.qr_code_2_rounded),
                    label: const Text('Join code'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white38),
                      minimumSize: const Size(0, 56),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      textStyle: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                const Spacer(),
                OutlinedButton.icon(
                  onPressed: ending ? null : onEndSession,
                  icon: ending
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.stop_circle_outlined, size: 22),
                  label: const Text('End session'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white38),
                    minimumSize: const Size(0, 56),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    textStyle: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
              ],
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final previewHeight = expandedPreview
                      ? (constraints.maxHeight * .72)
                            .clamp(260.0, 600.0)
                            .toDouble()
                      : (constraints.maxHeight * .34)
                            .clamp(132.0, 230.0)
                            .toDouble();
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(height: previewHeight, child: livePreview),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _slideButton(
                                context,
                                enabled: previousEnabled,
                                tooltip: 'Previous slide',
                                icon: Icons.arrow_back_rounded,
                                onPressed: () =>
                                    onSelectSlide(slides[currentIndex - 1]),
                              ),
                              Text(
                                'Slide ${currentIndex < 0 ? 1 : currentIndex + 1} of ${slides.length}',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              _slideButton(
                                context,
                                enabled: nextEnabled,
                                tooltip: 'Next slide',
                                icon: Icons.arrow_forward_rounded,
                                onPressed: () =>
                                    onSelectSlide(slides[currentIndex + 1]),
                              ),
                            ],
                          ),
                          if (canStartQuestion) ...[
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: startingQuestion
                                    ? null
                                    : onStartQuestion,
                                icon: startingQuestion
                                    ? const SizedBox.square(
                                        dimension: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.play_arrow_rounded,
                                        size: 26,
                                      ),
                                label: const Text('Start question'),
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFFD8F078),
                                  foregroundColor: const Color(0xFF1C2820),
                                  minimumSize: const Size.fromHeight(68),
                                  textStyle: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                          ] else if (canRevealCorrectAnswer) ...[
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: correctAnswerRevealed
                                    ? null
                                    : onRevealCorrectAnswer,
                                icon: Icon(
                                  correctAnswerRevealed
                                      ? Icons.check_circle_outline_rounded
                                      : Icons.visibility_rounded,
                                  size: 24,
                                ),
                                label: Text(
                                  correctAnswerRevealed
                                      ? 'Answer revealed'
                                      : 'Reveal correct answer',
                                ),
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFFD8F078),
                                  foregroundColor: const Color(0xFF1C2820),
                                  minimumSize: const Size.fromHeight(68),
                                  textStyle: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                          ],
                        ],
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
}

Widget _slideButton(
  BuildContext context, {
  required bool enabled,
  required String tooltip,
  required IconData icon,
  required VoidCallback onPressed,
}) => IconButton.filledTonal(
  tooltip: tooltip,
  onPressed: enabled ? onPressed : null,
  iconSize: 30,
  style: IconButton.styleFrom(
    minimumSize: const Size(68, 68),
    backgroundColor: const Color(0xFF35483A),
    foregroundColor: Colors.white,
    disabledBackgroundColor: const Color(0xFF2A382E),
    disabledForegroundColor: Colors.white30,
  ),
  icon: Icon(icon),
);
