import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mentimeter/features/presentation/data/models/slide_model.dart';
import 'package:mentimeter/features/presentation/presentation/providers/slide_builder_provider.dart';

import 'slide_builder_preview.dart';

class SlideBuilderPreviewPanel extends ConsumerWidget {
  const SlideBuilderPreviewPanel({super.key, this.allSlides = false});

  final bool allSlides;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(slideBuilderControllerProvider);
    final builder = ref.read(slideBuilderControllerProvider.notifier);
    if (!allSlides)
      return _preview(
        builder.currentSnapshot(),
        builder.currentSlide + 1,
        builder.slides.length,
      );

    final slides = List<Map<String, dynamic>>.of(builder.slides);
    slides[builder.currentSlide] = builder.currentSnapshot();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < slides.length; index++) ...[
          if (index > 0) const SizedBox(height: 28),
          _preview(slides[index], index + 1, slides.length),
        ],
      ],
    );
  }

  Widget _preview(Map<String, dynamic> slide, int number, int count) =>
      SlideBuilderPreview(
        type: (slide['type'] as SlideType).title,
        question: slide['question'] as String,
        options: List<String>.from(slide['options'] as List),
        optionImageUrls: List<String>.from(
          slide['optionImageUrls'] as List? ?? const [],
        ),
        allowMultiple: slide['allowMultiple'] as bool,
        showResults: slide['showResults'] as bool,
        showLabels: slide['showLabels'] as bool,
        scaleMin: slide['scaleMin'] as int,
        scaleMax: slide['scaleMax'] as int,
        scaleStyle: slide['scaleStyle'] as String,
        slideNumber: number,
        slideCount: count,
        backgroundImage: slide['backgroundImage'] as String?,
      );
}
