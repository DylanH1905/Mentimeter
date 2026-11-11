import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mentimeter/core/themes/app_colors.dart';
import 'package:mentimeter/features/reports_analytics/domain/entities/report_entity.dart';
import 'package:mentimeter/features/reports_analytics/presentation/providers/report_provider.dart';
import 'package:mentimeter/features/reports_analytics/presentation/widgets/report_bar_chart.dart';
import 'package:mentimeter/features/reports_analytics/presentation/widgets/report_stat_card.dart';

class SessionOverviewPage extends ConsumerStatefulWidget {
  const SessionOverviewPage({
    super.key,
    required this.sessionId,
    this.sessionName,
  });

  final String sessionId;
  final String? sessionName;

  @override
  ConsumerState<SessionOverviewPage> createState() =>
      _SessionOverviewPageState();
}

class _SessionOverviewPageState extends ConsumerState<SessionOverviewPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref
          .read(sessionReportControllerProvider.notifier)
          .load(widget.sessionId),
    );
  }

  String _formatDuration(Duration duration) {
    if (duration.inMinutes < 1) return '< 1 min';
    if (duration.inHours < 1) return '${duration.inMinutes} mins';
    final hours = duration.inHours;
    final mins = duration.inMinutes % 60;
    return mins > 0 ? '${hours}h ${mins}m' : '${hours}h';
  }

  String _formatDate(DateTime date) {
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
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '${months[date.month - 1]} ${date.day}, ${date.year} • $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(sessionReportControllerProvider);
    final theme = Theme.of(context);
    final report = state.report;

    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        title: Text(
          report?.presentationName ?? widget.sessionName ?? 'Session Overview',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
          tooltip: 'Back',
        ),
        actions: [
          if (report != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextButton.icon(
                onPressed: () {
                  context.push(
                    '/reports/sessions/${widget.sessionId}/export',
                    extra: report,
                  );
                },
                icon: const Icon(Icons.ios_share_rounded, size: 18),
                label: const Text('Export & Share'),
                style: TextButton.styleFrom(foregroundColor: AppColors.green),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Builder(
          builder: (context) {
            if (state.isLoading && report == null) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.error != null && report == null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        size: 48,
                        color: AppColors.coral,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Could not load session report.',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        state.error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.muted),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () => ref
                            .read(sessionReportControllerProvider.notifier)
                            .load(widget.sessionId),
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (report == null) {
              return const Center(child: Text('Session data not found.'));
            }

            final completionRatePct = (report.completionRate * 100).toInt();

            return RefreshIndicator(
              onRefresh: () => ref
                  .read(sessionReportControllerProvider.notifier)
                  .load(widget.sessionId),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 960),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header date
                        Row(
                          children: [
                            const Icon(
                              Icons.schedule_rounded,
                              size: 16,
                              color: AppColors.muted,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Conducted on ${_formatDate(report.startedAt)}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // Stat Cards Grid
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final isMobile = constraints.maxWidth < 600;
                            if (isMobile) {
                              return Column(
                                children: [
                                  ReportStatCard(
                                    icon: Icons.people_alt_rounded,
                                    value: '${report.participantCount}',
                                    label: 'Total Participants',
                                    color: AppColors.green,
                                  ),
                                  const SizedBox(height: 12),
                                  ReportStatCard(
                                    icon: Icons.timer_rounded,
                                    value: _formatDuration(report.duration),
                                    label: 'Session Duration',
                                    color: const Color(0xFF2E9E8A),
                                  ),
                                  const SizedBox(height: 12),
                                  ReportStatCard(
                                    icon: Icons.pie_chart_rounded,
                                    value: '$completionRatePct%',
                                    label: 'Completion Rate',
                                    color: AppColors.coral,
                                  ),
                                ],
                              );
                            }
                            return Row(
                              children: [
                                Expanded(
                                  child: ReportStatCard(
                                    icon: Icons.people_alt_rounded,
                                    value: '${report.participantCount}',
                                    label: 'Total Participants',
                                    color: AppColors.green,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: ReportStatCard(
                                    icon: Icons.timer_rounded,
                                    value: _formatDuration(report.duration),
                                    label: 'Session Duration',
                                    color: const Color(0xFF2E9E8A),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: ReportStatCard(
                                    icon: Icons.pie_chart_rounded,
                                    value: '$completionRatePct%',
                                    label: 'Completion Rate',
                                    color: AppColors.coral,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 32),

                        // Section Title: Question Breakdown
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Questions & Polls (${report.slideResults.length})',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.ink,
                              ),
                            ),
                            Text(
                              '${report.totalAnswers} total answers',
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        if (report.slideResults.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(32),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: const Center(
                              child: Text(
                                'No question results recorded for this session.',
                              ),
                            ),
                          )
                        else
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: report.slideResults.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final slide = report.slideResults[index];
                              return _SlideResultCard(
                                slide: slide,
                                index: index + 1,
                                participantCount: report.participantCount,
                                onTap: () {
                                  context.push(
                                    '/reports/sessions/${report.sessionId}/slides/${slide.slideId}',
                                    extra: {
                                      'report': report,
                                      'slideId': slide.slideId,
                                    },
                                  );
                                },
                              );
                            },
                          ),
                        const SizedBox(height: 32),

                        // Quick Export CTA Card
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.lime.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.green.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.file_download_outlined,
                                color: AppColors.green,
                                size: 32,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Ready to share or archive this report?',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Export as PDF or Excel spreadsheets, or share public link.',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: AppColors.ink.withOpacity(0.8),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.green,
                                ),
                                onPressed: () {
                                  context.push(
                                    '/reports/sessions/${widget.sessionId}/export',
                                    extra: report,
                                  );
                                },
                                child: const Text('Export Now'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SlideResultCard extends StatelessWidget {
  const _SlideResultCard({
    required this.slide,
    required this.index,
    required this.participantCount,
    required this.onTap,
  });

  final SlideResultEntity slide;
  final int index;
  final int participantCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responseRate = participantCount > 0
        ? ((slide.totalResponses / participantCount) * 100)
              .clamp(0, 100)
              .toInt()
        : 0;

    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: AppColors.green.withOpacity(0.12),
                    child: Text(
                      '$index',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.green,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          slide.question.isEmpty
                              ? 'Untitled Question'
                              : slide.question,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            SlideTypeChip(type: slide.type),
                            const SizedBox(width: 10),
                            Text(
                              '${slide.totalResponses} responses ($responseRate%)',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.bar_chart_rounded, color: AppColors.green),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
