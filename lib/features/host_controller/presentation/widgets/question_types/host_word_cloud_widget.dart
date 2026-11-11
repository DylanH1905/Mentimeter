import 'package:flutter/material.dart';

import '../../../../reports_analytics/presentation/widgets/report_bar_chart.dart';

class HostWordCloudWidget extends StatelessWidget {
  const HostWordCloudWidget({super.key, required this.words});

  final List<String> words;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        '${words.length} responses',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.labelLarge,
      ),
      const SizedBox(height: 12),
      SizedBox(
        height: 320,
        child: SingleChildScrollView(child: ReportWordCloud(words: words)),
      ),
    ],
  );
}
