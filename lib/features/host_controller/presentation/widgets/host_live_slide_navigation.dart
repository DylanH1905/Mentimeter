import 'package:flutter/material.dart';

class HostLiveSlideNavigationButton extends StatelessWidget {
  const HostLiveSlideNavigationButton({
    super.key,
    required this.isNext,
    required this.enabled,
    required this.onPressed,
  });

  final bool isNext;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton.filled(
    tooltip: isNext ? 'Next slide' : 'Previous slide',
    onPressed: enabled ? onPressed : null,
    style: IconButton.styleFrom(
      backgroundColor: const Color(0xCC29372E),
      foregroundColor: Colors.white,
      disabledBackgroundColor: const Color(0x6629372E),
      disabledForegroundColor: Colors.white30,
      minimumSize: const Size(52, 52),
    ),
    icon: Icon(
      isNext ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
    ),
  );
}
