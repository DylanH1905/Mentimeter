import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:mentimeter/core/themes/app_colors.dart';
import 'package:mentimeter/features/reports_analytics/domain/entities/report_entity.dart';
import 'package:mentimeter/features/reports_analytics/presentation/widgets/report_bar_chart.dart';

class QuestionDetailChartPage extends StatefulWidget {
  const QuestionDetailChartPage({
    super.key,
    required this.sessionReport,
    required this.slideId,
  });

  final SessionReportEntity sessionReport;
  final int slideId;

  @override
  State<QuestionDetailChartPage> createState() => _QuestionDetailChartPageState();
}

class _QuestionDetailChartPageState extends State<QuestionDetailChartPage> {
  late int _currentSlideId;

  @override
  void initState() {
    super.initState();
    _currentSlideId = widget.slideId;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final slides = widget.sessionReport.slideResults;
    final currentIndex = slides.indexWhere((s) => s.slideId == _currentSlideId);
    final currentSlide = currentIndex != -1
        ? slides[currentIndex]
        : (slides.isNotEmpty ? slides.first : null);

    if (currentSlide == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Question Details')),
        body: const Center(child: Text('No slide data available.')),
      );
    }

    final totalParticipants = widget.sessionReport.participantCount;
    final responseRate = totalParticipants > 0
        ? ((currentSlide.totalResponses / totalParticipants) * 100).clamp(0, 100).toInt()
        : 0;

    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        title: Text(
          'Slide ${currentIndex + 1} of ${slides.length}',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
          tooltip: 'Back to overview',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.chevron_left_rounded),
            tooltip: 'Previous question',
            onPressed: currentIndex > 0
                ? () {
                    setState(() {
                      _currentSlideId = slides[currentIndex - 1].slideId;
                    });
                  }
                : null,
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right_rounded),
            tooltip: 'Next question',
            onPressed: currentIndex < slides.length - 1
                ? () {
                    setState(() {
                      _currentSlideId = slides[currentIndex + 1].slideId;
                    });
                  }
                : null,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 880),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Slide Question Header Card
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            SlideTypeChip(type: currentSlide.type),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.green.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${currentSlide.totalResponses} / $totalParticipants responses ($responseRate%)',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.green,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          currentSlide.question.isEmpty
                              ? 'Question without title'
                              : currentSlide.question,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.ink,
                          ),
                        ),
                        if (currentSlide.type == 'scale' && currentSlide.averageScore != null) ...[
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Icon(Icons.star_rounded, color: Colors.amber, size: 22),
                              const SizedBox(width: 6),
                              Text(
                                'Average Score: ${currentSlide.averageScore!.toStringAsFixed(1)} / 5.0',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: AppColors.ink,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Chart View Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _chartTypeHeading(currentSlide.type),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.ink,
                        ),
                      ),
                      Text(
                        'Session: ${widget.sessionReport.presentationName}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Chart Content Card
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: _buildChartContent(currentSlide),
                  ),

                  const SizedBox(height: 24),

                  // Bottom slide navigator buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (currentIndex > 0)
                        OutlinedButton.icon(
                          onPressed: () {
                            setState(() {
                              _currentSlideId = slides[currentIndex - 1].slideId;
                            });
                          },
                          icon: const Icon(Icons.arrow_back_rounded),
                          label: const Text('Previous Question'),
                        )
                      else
                        const SizedBox.shrink(),
                      if (currentIndex < slides.length - 1)
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.green,
                          ),
                          onPressed: () {
                            setState(() {
                              _currentSlideId = slides[currentIndex + 1].slideId;
                            });
                          },
                          icon: const Icon(Icons.arrow_forward_rounded),
                          label: const Text('Next Question'),
                        )
                      else
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.green,
                          ),
                          onPressed: () => context.pop(),
                          icon: const Icon(Icons.check_rounded),
                          label: const Text('Back to Overview'),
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

  String _chartTypeHeading(String type) => switch (type) {
        'multiple_choice' => 'Response Breakdown (Bar Chart)',
        'scale' => 'Rating Distribution',
        'word_cloud' => 'Word Frequency Cloud',
        'open_ended' => 'Attendee Submissions',
        _ => 'Results',
      };

  Widget _buildChartContent(SlideResultEntity slide) {
    switch (slide.type) {
      case 'word_cloud':
        return Column(
          children: [
            const Text(
              'Word sizes correlate with response frequency',
              style: TextStyle(fontSize: 12, color: AppColors.muted),
            ),
            const SizedBox(height: 24),
            ReportWordCloud(words: slide.wordCloudWords),
            const SizedBox(height: 16),
          ],
        );
      case 'open_ended':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${slide.openEndedAnswers.length} responses recorded',
              style: const TextStyle(fontSize: 13, color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            ReportOpenEndedList(answers: slide.openEndedAnswers),
          ],
        );
      case 'multiple_choice':
      case 'scale':
      default:
        return ReportBarChart(answerCounts: slide.answerCounts);
    }
  }
}
