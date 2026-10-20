import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mentimeter/features/presentation/presentation/providers/slide_builder_provider.dart';

class SlideBuilderSlideList extends ConsumerWidget {
  const SlideBuilderSlideList({super.key, required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(slideBuilderControllerProvider);
    final builder = ref.read(slideBuilderControllerProvider.notifier);
    return SizedBox(
      height: compact ? 68 : null,
      child: ReorderableListView.builder(
        scrollDirection: compact ? Axis.horizontal : Axis.vertical,
        buildDefaultDragHandles: false,
        shrinkWrap: !compact,
        physics: compact
            ? const ClampingScrollPhysics()
            : const NeverScrollableScrollPhysics(),
        itemCount: builder.slides.length,
        onReorder: builder.reorderSlides,
        itemBuilder: (context, index) {
          final active = index == builder.currentSlide;
          final question = active
              ? builder.question.text
              : builder.slides[index]['question'] as String;
          if (compact) {
            final colors = Theme.of(context).colorScheme;
            return Card(
              key: ObjectKey(builder.slides[index]),
              margin: const EdgeInsets.only(right: 8),
              color: active ? colors.secondaryContainer : colors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(
                    color: active ? colors.primary : colors.outlineVariant),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => builder.selectSlide(index),
                child: SizedBox(
                  width: 184,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      children: [
                        ReorderableDragStartListener(
                          index: index,
                          child: Icon(Icons.drag_indicator_rounded,
                              size: 18, color: colors.onSurfaceVariant),
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Slide ${index + 1}',
                                  style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700)),
                              Text(question.isEmpty ? 'New slide' : question,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: colors.onSurfaceVariant)),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: builder.slides.length <= 1
                              ? null
                              : () => builder.removeSlide(index),
                          icon: const Icon(Icons.close_rounded, size: 18),
                          tooltip: 'Remove slide ${index + 1}',
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints.tightFor(
                            width: 32,
                            height: 36,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }

          return ListTile(
            key: ObjectKey(builder.slides[index]),
            dense: true,
            selected: active,
            selectedTileColor: Theme.of(context).colorScheme.secondaryContainer,
            leading: ReorderableDragStartListener(
              index: index,
              child: const Icon(Icons.drag_handle_rounded),
            ),
            title: Text('Slide ${index + 1}',
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(question.isEmpty ? 'New slide' : question,
                maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: IconButton(
              onPressed: builder.slides.length <= 1
                  ? null
                  : () => builder.removeSlide(index),
              icon: const Icon(Icons.delete_outline_rounded),
              tooltip: 'Remove slide ${index + 1}',
            ),
            onTap: () => builder.selectSlide(index),
          );
        },
      ),
    );
  }
}
