import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Twinkling 4-point sparkles painted over a widget.
/// Set [drift] to true to make them float slowly upwards.
class SparkleOverlay extends StatefulWidget {
  final int count;
  final Color color;
  final double maxSize;
  final bool drift;
  final double maxOpacity;
  final int seed;

  const SparkleOverlay({
    super.key,
    this.count = 18,
    this.color = Colors.white,
    this.maxSize = 10,
    this.drift = false,
    this.maxOpacity = 1.0,
    this.seed = 7,
  });

  @override
  State<SparkleOverlay> createState() => _SparkleOverlayState();
}

class _SparkleOverlayState extends State<SparkleOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Sparkle> _sparkles;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();

    final rnd = math.Random(widget.seed);
    _sparkles = List.generate(widget.count, (_) {
      return _Sparkle(
        x: rnd.nextDouble(),
        y: rnd.nextDouble(),
        size: widget.maxSize * (0.4 + rnd.nextDouble() * 0.6),
        phase: rnd.nextDouble(),
        twinkles: 3 + rnd.nextInt(4), // twinkles per 12s loop
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _SparklePainter(
            animation: _controller,
            sparkles: _sparkles,
            color: widget.color,
            drift: widget.drift,
            maxOpacity: widget.maxOpacity,
          ),
        ),
      ),
    );
  }
}

class _Sparkle {
  final double x, y, size, phase;
  final int twinkles;
  const _Sparkle({
    required this.x,
    required this.y,
    required this.size,
    required this.phase,
    required this.twinkles,
  });
}

class _SparklePainter extends CustomPainter {
  final Animation<double> animation;
  final List<_Sparkle> sparkles;
  final Color color;
  final bool drift;
  final double maxOpacity;

  _SparklePainter({
    required this.animation,
    required this.sparkles,
    required this.color,
    required this.drift,
    required this.maxOpacity,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    for (final s in sparkles) {
      // 0 → 1 → 0 twinkle
      final tw = (math.sin((t * s.twinkles + s.phase) * 2 * math.pi) + 1) / 2;
      final opacity = (0.15 + 0.85 * tw) * maxOpacity;

      var x = s.x;
      var y = s.y;
      if (drift) {
        y = (s.y - t) % 1.0; // one full trip up the screen per loop
        x = s.x + math.sin((t + s.phase) * 2 * math.pi) * 0.02; // sway
      }

      final center = Offset(x * size.width, y * size.height);
      final r = s.size * (0.6 + 0.4 * tw);
      final alpha = (opacity * 255).round().clamp(0, 255);

      // Soft glow
      canvas.drawCircle(
        center,
        r * 0.6,
        Paint()
          ..color = color.withAlpha((alpha * 0.4).round())
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.6),
      );

      // 4-point star
      final path = Path()
        ..moveTo(center.dx, center.dy - r)
        ..lineTo(center.dx + r * 0.22, center.dy - r * 0.22)
        ..lineTo(center.dx + r, center.dy)
        ..lineTo(center.dx + r * 0.22, center.dy + r * 0.22)
        ..lineTo(center.dx, center.dy + r)
        ..lineTo(center.dx - r * 0.22, center.dy + r * 0.22)
        ..lineTo(center.dx - r, center.dy)
        ..lineTo(center.dx - r * 0.22, center.dy - r * 0.22)
        ..close();
      canvas.drawPath(path, Paint()..color = color.withAlpha(alpha));
    }
  }

  @override
  bool shouldRepaint(covariant _SparklePainter oldDelegate) => false;
}

/// Gently bobs its child up and down forever.
class FloatingWidget extends StatefulWidget {
  final Widget child;
  final double distance;
  final Duration duration;

  const FloatingWidget({
    super.key,
    required this.child,
    this.distance = 8,
    this.duration = const Duration(milliseconds: 2200),
  });

  @override
  State<FloatingWidget> createState() => _FloatingWidgetState();
}

class _FloatingWidgetState extends State<FloatingWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final v = Curves.easeInOut.transform(_controller.value);
        return Transform.translate(
          offset: Offset(0, -widget.distance * v),
          child: child,
        );
      },
    );
  }
}

/// Rocks its child left and right (used for the waving hand).
class Wiggle extends StatefulWidget {
  final Widget child;
  const Wiggle({super.key, required this.child});

  @override
  State<Wiggle> createState() => _WiggleState();
}

class _WiggleState extends State<Wiggle> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) => Transform.rotate(
        angle: (Curves.easeInOut.transform(_controller.value) - 0.5) * 0.6,
        alignment: Alignment.bottomCenter,
        child: child,
      ),
    );
  }
}

/// Fades and slides its child up when it first appears.
/// [delayMs] lets you stagger several sections one after another.
class FadeSlideIn extends StatefulWidget {
  final Widget child;
  final int delayMs;
  final double offsetY;

  const FadeSlideIn({
    super.key,
    required this.child,
    this.delayMs = 0,
    this.offsetY = 28,
  });

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    final total = widget.delayMs + 650;
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: total),
    )..forward();
    // Interval = wait for the delay, then animate (no Timers needed)
    _anim = CurvedAnimation(
      parent: _controller,
      curve: Interval(widget.delayMs / total, 1.0, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: _anim.value,
        child: Transform.translate(
          offset: Offset(0, (1 - _anim.value) * widget.offsetY),
          child: child,
        ),
      ),
    );
  }
}
