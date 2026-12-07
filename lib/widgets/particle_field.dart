import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../core/palette.dart';
import '../core/theme.dart';

/// A living constellation behind the whole site. Particles drift, link up
/// when close, and scatter away from the pointer.
class ParticleField extends StatefulWidget {
  const ParticleField({super.key, required this.mouse, required this.palette});

  final ValueNotifier<Offset?> mouse;
  final Palette palette;

  @override
  State<ParticleField> createState() => _ParticleFieldState();
}

class _Particle {
  _Particle(this.pos, this.vel, this.radius, this.colorIndex);
  Offset pos;
  Offset vel;
  final double radius;
  final int colorIndex;
}

class _ParticleFieldState extends State<ParticleField>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _particles = <_Particle>[];
  final _frame = ValueNotifier<int>(0);
  final _random = Random();
  Size _size = Size.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick)..start();
  }

  void _seed(Size size) {
    _particles.clear();
    final count = (size.width * size.height / 16000).clamp(30, 110).toInt();
    for (var i = 0; i < count; i++) {
      final angle = _random.nextDouble() * pi * 2;
      final speed = 0.15 + _random.nextDouble() * 0.35;
      _particles.add(_Particle(
        Offset(_random.nextDouble() * size.width,
            _random.nextDouble() * size.height),
        Offset(cos(angle) * speed, sin(angle) * speed),
        0.8 + _random.nextDouble() * 1.8,
        _random.nextInt(3),
      ));
    }
  }

  void _tick(Duration _) {
    if (_size == Size.zero) return;
    final mouse = widget.mouse.value;
    for (final p in _particles) {
      var pos = p.pos + p.vel;
      if (mouse != null) {
        final delta = pos - mouse;
        final d = delta.distance;
        if (d < 120 && d > 0.01) {
          pos += delta / d * (120 - d) * 0.03;
        }
      }
      // Wrap around the edges so the field never empties.
      var x = pos.dx;
      var y = pos.dy;
      if (x < -10) x = _size.width + 10;
      if (x > _size.width + 10) x = -10;
      if (y < -10) y = _size.height + 10;
      if (y > _size.height + 10) y = -10;
      p.pos = Offset(x, y);
    }
    _frame.value++;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final size = constraints.biggest;
      if (size != _size) {
        _size = size;
        _seed(size);
      }
      return RepaintBoundary(
        child: CustomPaint(
          size: size,
          painter: _FieldPainter(
            particles: _particles,
            mouse: widget.mouse,
            palette: widget.palette,
            repaint: _frame,
          ),
        ),
      );
    });
  }
}

class _FieldPainter extends CustomPainter {
  _FieldPainter({
    required this.particles,
    required this.mouse,
    required this.palette,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final List<_Particle> particles;
  final ValueNotifier<Offset?> mouse;
  final Palette palette;

  static const _linkDistance = 120.0;
  static const _mouseDistance = 180.0;

  @override
  void paint(Canvas canvas, Size size) {
    final colors = palette.colors;
    final line = Paint()..strokeWidth = 0.6;

    for (var i = 0; i < particles.length; i++) {
      final a = particles[i];
      for (var j = i + 1; j < particles.length; j++) {
        final b = particles[j];
        final d = (a.pos - b.pos).distance;
        if (d < _linkDistance) {
          line.color = colors[a.colorIndex].o((1 - d / _linkDistance) * 0.18);
          canvas.drawLine(a.pos, b.pos, line);
        }
      }
    }

    final m = mouse.value;
    if (m != null) {
      final mouseLine = Paint()..strokeWidth = 0.8;
      for (final p in particles) {
        final d = (p.pos - m).distance;
        if (d < _mouseDistance) {
          mouseLine.color =
              colors[p.colorIndex].o((1 - d / _mouseDistance) * 0.45);
          canvas.drawLine(p.pos, m, mouseLine);
        }
      }
    }

    final dot = Paint();
    for (final p in particles) {
      dot.color = colors[p.colorIndex].o(0.75);
      canvas.drawCircle(p.pos, p.radius, dot);
    }
  }

  @override
  bool shouldRepaint(covariant _FieldPainter oldDelegate) => true;
}
