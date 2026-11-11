import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mentimeter/features/presentation/data/models/slide_model.dart';
import 'package:mentimeter/features/presentation/data/models/slide_model.dart';
import 'package:mentimeter/features/presentation/presentation/providers/slide_builder_provider.dart';

import '../../../../../core/themes/app_colors.dart';
import 'slide_builder_fields.dart';
import 'slide_builder_type.dart';
import 'slide_builder_slide_list.dart';
import 'slide_builder_background_settings.dart';
import 'slide_builder_type_settings.dart';

class SlideBuilderEditor extends ConsumerWidget {
  const SlideBuilderEditor({super.key, required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(slideBuilderControllerProvider);
    final builder = ref.read(slideBuilderControllerProvider.notifier);
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'SLIDE ${builder.currentSlide + 1} OF ${builder.slides.length}',
          style: TextStyle(
            fontSize: 12,
            letterSpacing: 1.3,
            fontWeight: FontWeight.w800,
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        SlideBuilderSlideList(compact: compact),
        const SizedBox(height: 18),
        Text(
          'Build your question',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: colors.onSurface,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'Choose a format, then make it your own.',
          style: TextStyle(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 22),
        _panel(
          context,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SlideBuilderFieldLabel('QUESTION TYPE'),
              const SizedBox(height: 10),
              SlideBuilderType(
                selectedType: builder.type,
                onTypeChanged: (type) {
                  builder.type = type;
                  if (type == SlideType.luckydraw) {
                    builder.questionTimeSeconds = 0;
                  }
                  builder.edit();
                },
              ),
              const SizedBox(height: 20),
              const SlideBuilderFieldLabel('YOUR QUESTION'),
              const SizedBox(height: 8),
              TextField(
                controller: builder.question,
                maxLines: 3,
                minLines: 2,
                onChanged: (_) => builder.edit(),
                decoration: slideBuilderInputDecoration(
                  context,
                  'Ask your audience a question',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _panel(context, child: const SlideBuilderTypeSettings()),
        const SizedBox(height: 14),
        _panel(context, child: const SlideBuilderBackgroundSettings()),
        const SizedBox(height: 14),
        _panel(
          context,
          child: SlideBuilderToggleRow(
            icon: Icons.visibility_outlined,
            label: 'Show results to audience',
            value: builder.showResults,
            onChanged: (value) {
              builder.showResults = value;
              builder.edit();
            },
          ),
        ),
      ],
    );
  }

  Widget _panel(BuildContext context, {required Widget child}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      boxShadow: [
        BoxShadow(
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.transparent
              : AppColors.shadow,
          blurRadius: 14,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: child,
  );
}
