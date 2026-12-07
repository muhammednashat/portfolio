import 'package:flutter/material.dart';

import '../core/palette.dart';
import '../core/theme.dart';
import 'reveal.dart';

/// Centred, width-limited page section.
class Section extends StatelessWidget {
  const Section({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mobile = isMobile(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: mobile ? 20 : 40,
            vertical: mobile ? 70 : 110,
          ),
          child: child,
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.kicker, required this.title});

  final String kicker;
  final String title;

  @override
  Widget build(BuildContext context) {
    final palette = PaletteScope.of(context).palette;
    final mobile = isMobile(context);
    return Reveal(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(kicker, style: mono(14, color: palette.a)),
          const SizedBox(height: 12),
          Text(title, style: display(mobile ? 38 : 58)),
          const SizedBox(height: 18),
          Container(
            width: 90,
            height: 4,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              gradient: palette.gradient(),
            ),
          ),
        ],
      ),
    );
  }
}

/// Text painted with a gradient that slowly flows sideways.
class FlowingGradientText extends StatefulWidget {
  const FlowingGradientText(
    this.text, {
    super.key,
    required this.style,
    this.textAlign,
  });

  final String text;
  final TextStyle style;
  final TextAlign? textAlign;

  @override
  State<FlowingGradientText> createState() => _FlowingGradientTextState();
}

class _FlowingGradientTextState extends State<FlowingGradientText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = PaletteScope.of(context).palette;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (bounds) => LinearGradient(
          colors: [palette.a, palette.b, palette.c, palette.a],
          tileMode: TileMode.repeated,
          transform: _SlideGradient(_controller.value),
        ).createShader(bounds),
        child: child,
      ),
      child: Text(widget.text, style: widget.style, textAlign: widget.textAlign),
    );
  }
}

class _SlideGradient extends GradientTransform {
  const _SlideGradient(this.t);
  final double t;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(-bounds.width * t, 0, 0);
}

/// Small green "online" dot that pulses.
class PulseDot extends StatefulWidget {
  const PulseDot({super.key, this.color = const Color(0xFF00E676)});
  final Color color;

  @override
  State<PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 18,
      height: 18,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          return Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 8 + 10 * t,
                height: 8 + 10 * t,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.color.o(0.5 * (1 - t)),
                ),
              ),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.color,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class TagChip extends StatelessWidget {
  const TagChip(this.label, {super.key, this.highlight = false});

  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final palette = PaletteScope.of(context).palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(100),
        color: highlight ? palette.a.o(0.12) : Colors.white.o(0.04),
        border: Border.all(
          color: highlight ? palette.a.o(0.5) : Colors.white.o(0.1),
        ),
      ),
      child: Text(
        label,
        style: mono(12, color: highlight ? palette.a : kText.o(0.85)),
      ),
    );
  }
}

/// Dark card with a thin border that lifts and glows on hover.
class GlassCard extends StatefulWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(28),
    this.radius = 24,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;

  @override
  State<GlassCard> createState() => _GlassCardState();
}

class _GlassCardState extends State<GlassCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final palette = PaletteScope.of(context).palette;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(0, _hover ? -6 : 0, 0),
        padding: widget.padding,
        decoration: BoxDecoration(
          color: kSurface.o(0.72),
          borderRadius: BorderRadius.circular(widget.radius),
          border: Border.all(
            color: _hover ? palette.a.o(0.45) : Colors.white.o(0.08),
          ),
          boxShadow: [
            BoxShadow(
              color: _hover ? palette.b.o(0.25) : Colors.black.o(0.3),
              blurRadius: _hover ? 40 : 20,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        child: widget.child,
      ),
    );
  }
}
