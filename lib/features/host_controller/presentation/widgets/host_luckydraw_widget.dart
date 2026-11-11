import 'dart:math';

import 'package:flutter/material.dart';

import '../../domain/entities/live_entity.dart';

class HostLuckydrawWidget extends StatefulWidget {
  const HostLuckydrawWidget({super.key, required this.participants});

  final List<LiveParticipant> participants;

  @override
  State<HostLuckydrawWidget> createState() => _HostLuckydrawWidgetState();
}

class _HostLuckydrawWidgetState extends State<HostLuckydrawWidget>
    with SingleTickerProviderStateMixin {
  static const _colors = [
    Color(0xFFEE765E),
    Color(0xFFF6C65B),
    Color(0xFF8FCB9B),
    Color(0xFF5EB5AA),
    Color(0xFF7699D4),
    Color(0xFFAC83CA),
    Color(0xFFE88AA8),
    Color(0xFFEF9A62),
  ];

  final _random = Random();
  late final AnimationController _controller;
  Animation<double>? _rotationAnimation;
  List<LiveParticipant>? _drawParticipants;
  LiveParticipant? _pendingWinner;
  LiveParticipant? _winner;
  double _rotation = 0;

  bool get _isDrawing => _controller.isAnimating;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )
      ..addListener(_updateRotation)
      ..addStatusListener(_finishDraw);
  }

  void _updateRotation() {
    final animation = _rotationAnimation;
    if (animation == null || !mounted) return;
    setState(() => _rotation = animation.value);
  }

  void _finishDraw(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;
    setState(() {
      _winner = _pendingWinner;
      _rotation %= 2 * pi;
    });
  }

  void _startDraw() {
    if (_isDrawing || widget.participants.isEmpty) return;

    final participants = List<LiveParticipant>.of(widget.participants);
    final winnerIndex = _random.nextInt(participants.length);
    final sliceAngle = 2 * pi / participants.length;
    final targetModulo =
        (2 * pi - ((winnerIndex + .5) * sliceAngle) % (2 * pi)) % (2 * pi);
    final currentModulo = _rotation % (2 * pi);
    final delta = (targetModulo - currentModulo + 2 * pi) % (2 * pi);
    final fullTurns = 5 + _random.nextInt(3);

    setState(() {
      _drawParticipants = participants;
      _pendingWinner = participants[winnerIndex];
      _winner = null;
      _rotationAnimation =
          Tween<double>(
            begin: _rotation,
            end: _rotation + fullTurns * 2 * pi + delta,
          ).animate(
            CurvedAnimation(parent: _controller, curve: Curves.decelerate),
          );
    });

    _controller
      ..reset()
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final participants = _drawParticipants ?? widget.participants;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wheelSize = min(420.0, constraints.maxWidth).toDouble();
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${participants.length} participants in the draw',
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 18),
            if (participants.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Text(
                  'Waiting for participants to join.',
                  style: TextStyle(color: Colors.white70),
                ),
              )
            else ...[
              SizedBox(
                width: wheelSize,
                height: wheelSize,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    CustomPaint(
                      size: Size.square(wheelSize),
                      painter: _LuckydrawWheelPainter(
                        participants: participants,
                        colors: _colors,
                        rotation: _rotation,
                      ),
                    ),
                    Positioned(
                      top: -8,
                      child: CustomPaint(
                        size: const Size(28, 30),
                        painter: const _WheelPointerPainter(),
                      ),
                    ),
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: const Color(0xFF29372E),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                      child: const Icon(
                        Icons.casino_rounded,
                        color: Color(0xFFD8F078),
                        size: 28,
                      ),
                    ),
                  ],
                ),
              ),
              if (_winner != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD8F078),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    'Winner: ${_winner!.nickname}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF29372E),
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ],
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _isDrawing || widget.participants.isEmpty
                  ? null
                  : _startDraw,
              icon: Icon(
                _isDrawing
                    ? Icons.hourglass_top_rounded
                    : Icons.play_arrow_rounded,
              ),
              label: Text(
                _isDrawing
                    ? 'Drawing…'
                    : _winner == null
                    ? 'Spin the wheel'
                    : 'Spin again',
              ),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFD8F078),
                foregroundColor: const Color(0xFF1C2820),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _LuckydrawWheelPainter extends CustomPainter {
  const _LuckydrawWheelPainter({
    required this.participants,
    required this.colors,
    required this.rotation,
  });

  final List<LiveParticipant> participants;
  final List<Color> colors;
  final double rotation;

  @override
  void paint(Canvas canvas, Size size) {
    if (participants.isEmpty) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2 - 7;
    final bounds = Rect.fromCircle(center: center, radius: radius);
    final sliceAngle = 2 * pi / participants.length;
    final separatorPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    canvas.drawShadow(
      Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
      Colors.black.withValues(alpha: .35),
      8,
      true,
    );

    for (var index = 0; index < participants.length; index++) {
      final startAngle = -pi / 2 + rotation + index * sliceAngle;
      final path = Path()
        ..moveTo(center.dx, center.dy)
        ..arcTo(bounds, startAngle, sliceAngle, false)
        ..close();
      canvas.drawPath(
        path,
        Paint()..color = colors[index % colors.length],
      );
      canvas.drawPath(path, separatorPaint);
      _drawLabel(
        canvas,
        center,
        radius,
        startAngle + sliceAngle / 2,
        sliceAngle,
        participants[index].nickname,
      );
    }

    canvas.drawCircle(center, radius, separatorPaint);
  }

  void _drawLabel(
    Canvas canvas,
    Offset center,
    double radius,
    double angle,
    double sliceAngle,
    String nickname,
  ) {
    final labelRadius = radius * .62;
    final arcLength = labelRadius * sliceAngle;
    final fontSize = (arcLength * .45).clamp(7.0, 14.0).toDouble();
    final textPainter = TextPainter(
      text: TextSpan(
        text: nickname,
        style: TextStyle(
          color: Colors.white,
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          shadows: const [
            Shadow(color: Colors.black54, blurRadius: 3),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: max(24.0, arcLength * .82).toDouble());

    final position = Offset(
      center.dx + cos(angle) * labelRadius,
      center.dy + sin(angle) * labelRadius,
    );
    var textAngle = angle;
    final normalizedAngle = angle % (2 * pi);
    if (normalizedAngle > pi / 2 && normalizedAngle < 3 * pi / 2) {
      textAngle += pi;
    }

    canvas.save();
    canvas.translate(position.dx, position.dy);
    canvas.rotate(textAngle);
    textPainter.paint(
      canvas,
      Offset(-textPainter.width / 2, -textPainter.height / 2),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LuckydrawWheelPainter oldDelegate) =>
      oldDelegate.rotation != rotation ||
      oldDelegate.participants != participants ||
      oldDelegate.colors != colors;
}

class _WheelPointerPainter extends CustomPainter {
  const _WheelPointerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawShadow(path, Colors.black54, 4, true);
    canvas.drawPath(path, Paint()..color = const Color(0xFFD8F078));
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF29372E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _WheelPointerPainter oldDelegate) => false;
}
