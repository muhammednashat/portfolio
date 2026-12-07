import 'package:flutter/material.dart';

import '../core/palette.dart';
import '../core/theme.dart';

class GlowButton extends StatefulWidget {
  const GlowButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.primary = true,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;

  @override
  State<GlowButton> createState() => _GlowButtonState();
}

class _GlowButtonState extends State<GlowButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final palette = PaletteScope.of(context).palette;
    final fg = widget.primary ? const Color(0xFF07070D) : kText;
    final decoration = widget.primary
        ? BoxDecoration(
            gradient: palette.gradient(),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.transparent),
            boxShadow: [
              BoxShadow(
                color: palette.b.o(_hover ? 0.6 : 0.3),
                blurRadius: _hover ? 36 : 20,
                offset: const Offset(0, 10),
              ),
            ],
          )
        : BoxDecoration(
            color: Colors.white.o(_hover ? 0.08 : 0.03),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _hover ? palette.a : Colors.white.o(0.18),
            ),
          );

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _hover ? 1.04 : 1,
          duration: const Duration(milliseconds: 180),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: decoration,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(widget.icon, size: 18, color: fg),
                const SizedBox(width: 10),
                Text(
                  widget.label,
                  style: bodyText(15,
                      color: fg, weight: FontWeight.w600, height: 1.2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Follows the pointer a little while hovered, like it is magnetised.
class Magnetic extends StatefulWidget {
  const Magnetic({super.key, required this.child, this.strength = 0.35});

  final Widget child;
  final double strength;

  @override
  State<Magnetic> createState() => _MagneticState();
}

class _MagneticState extends State<Magnetic> {
  Offset _offset = Offset.zero;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onHover: (event) {
        final size = context.size;
        if (size == null) return;
        final center = Offset(size.width / 2, size.height / 2);
        setState(() => _offset = (event.localPosition - center) * widget.strength);
      },
      onExit: (_) => setState(() => _offset = Offset.zero),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: TweenAnimationBuilder<Offset>(
          tween: Tween<Offset>(end: _offset),
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) =>
              Transform.translate(offset: value, child: child),
          child: widget.child,
        ),
      ),
    );
  }
}
