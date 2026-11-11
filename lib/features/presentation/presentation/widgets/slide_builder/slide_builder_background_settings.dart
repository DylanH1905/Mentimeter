import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mentimeter/features/presentation/presentation/providers/slide_builder_provider.dart';

import 'slide_builder_fields.dart';

class SlideBuilderBackgroundSettings extends ConsumerWidget {
  const SlideBuilderBackgroundSettings({super.key});

  static const _backgrounds = [
    'assets/background/001.jpg',
    'assets/background/002.jpg',
    'assets/background/003.jpg',
    'assets/background/004.jpg',
    'assets/background/005.jpg',
    'assets/background/006.jpg',
    'assets/background/007.jpg',
    'assets/background/008.jpg',
    'assets/background/009.jpg',
    'assets/background/010.jpg',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(slideBuilderControllerProvider);
    final builder = ref.read(slideBuilderControllerProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SlideBuilderFieldLabel('SLIDE BACKGROUND'),
        const SizedBox(height: 8),
        Text(
          'Choose an image, or keep the default background.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 12,
          children: [
            _BackgroundOption(
              label: 'Default',
              selected: builder.backgroundImage == null,
              onTap: () {
                builder.backgroundImage = null;
                builder.edit();
              },
              child: const ColoredBox(
                color: Color(0xFF202D25),
                child: Center(
                  child: Text(
                    'Aa',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
            for (final asset in _backgrounds)
              _BackgroundOption(
                label: asset.split('/').last.substring(0, 3),
                selected: builder.backgroundImage == asset,
                onTap: () {
                  builder.backgroundImage = asset;
                  builder.edit();
                },
                child: Image.asset(asset, fit: BoxFit.cover),
              ),
          ],
        ),
      ],
    );
  }
}

class _BackgroundOption extends StatelessWidget {
  const _BackgroundOption({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Background $label',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: SizedBox(
          width: 76,
          child: Column(
            children: [
              Container(
                height: 54,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: selected
                        ? colorScheme.primary
                        : colorScheme.outlineVariant,
                    width: selected ? 2 : 1,
                  ),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    child,
                    if (selected)
                      Align(
                        alignment: Alignment.topRight,
                        child: Container(
                          margin: const EdgeInsets.all(3),
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            size: 12,
                            color: colorScheme.onPrimary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: selected ? FontWeight.w700 : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
