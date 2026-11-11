import 'package:flutter/material.dart';

class ReactionOverlay extends StatefulWidget {
  const ReactionOverlay({super.key, required this.fromCorners});

  final bool fromCorners;

  @override
  State<ReactionOverlay> createState() => ReactionOverlayState();
}

class ReactionOverlayState extends State<ReactionOverlay> {
  static const reactionAssets = {
    'like': 'assets/icons/reaction/like.png',
    'haha': 'assets/icons/reaction/haha.png',
    'heart': 'assets/icons/reaction/heart.png',
    'sad': 'assets/icons/reaction/sad.png',
    'care': 'assets/icons/reaction/care.png',
  };

  final List<_Reaction> _reactions = [];
  int _nextId = 0;

  void addReaction(String type) {
    final normalizedType = type.toLowerCase();
    if (!mounted || !reactionAssets.containsKey(normalizedType)) return;
    setState(() {
      _reactions.add(_Reaction(id: _nextId++, type: normalizedType));
    });
  }

  void _removeReaction(int id) {
    if (!mounted) return;
    setState(() => _reactions.removeWhere((reaction) => reaction.id == id));
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: LayoutBuilder(
      builder: (context, constraints) => Stack(
        clipBehavior: Clip.none,
        children: [
          for (final reaction in _reactions)
            Positioned(
              left: widget.fromCorners
                  ? (reaction.id.isEven
                        ? 12
                        : (constraints.maxWidth - 64)
                              .clamp(0, constraints.maxWidth)
                              .toDouble())
                  : constraints.maxWidth *
                        (0.16 + ((reaction.id * 37) % 68) / 100),
              bottom: widget.fromCorners ? 12 : 8,
              child: _ReactionAnimation(
                key: ValueKey(reaction.id),
                asset: reactionAssets[reaction.type]!,
                onComplete: () => _removeReaction(reaction.id),
              ),
            ),
        ],
      ),
    ),
  );
}

class _Reaction {
  const _Reaction({required this.id, required this.type});

  final int id;
  final String type;
}

class _ReactionAnimation extends StatefulWidget {
  const _ReactionAnimation({
    super.key,
    required this.asset,
    required this.onComplete,
  });

  final String asset;
  final VoidCallback onComplete;

  @override
  State<_ReactionAnimation> createState() => _ReactionAnimationState();
}

class _ReactionAnimationState extends State<_ReactionAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1250),
  )..forward();

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) widget.onComplete();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, child) {
      final progress = _controller.value;
      final opacity = progress < 0.65 ? 1.0 : (1 - progress) / 0.35;
      return Opacity(
        opacity: opacity.clamp(0, 1).toDouble(),
        child: Transform.translate(
          offset: Offset(0, -210 * Curves.easeOutCubic.transform(progress)),
          child: Transform.scale(
            scale: 0.45 + Curves.easeOutBack.transform(progress) * 1.1,
            child: child,
          ),
        ),
      );
    },
    child: Image.asset(widget.asset, width: 52, height: 52),
  );
}
