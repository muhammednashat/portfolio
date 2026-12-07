import 'package:flutter/material.dart';

import '../core/data.dart';
import '../core/links.dart';
import '../core/palette.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../widgets/reveal.dart';

class ProjectsSection extends StatelessWidget {
  const ProjectsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Section(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(kicker: '// 01. selected work', title: "Things I've built."),
          const SizedBox(height: 50),
          LayoutBuilder(builder: (context, constraints) {
            final columns = constraints.maxWidth > 1000
                ? 3
                : constraints.maxWidth > 640
                    ? 2
                    : 1;
            const gap = 24.0;
            final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (var i = 0; i < projects.length; i++)
                  SizedBox(
                    width: width,
                    child: Reveal(
                      delay: Duration(milliseconds: 150 * i),
                      offset: const Offset(0, 60),
                      child: TiltCard(project: projects[i], index: i),
                    ),
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }
}

/// A card that tilts in 3D towards the pointer, with a spotlight that
/// follows the cursor across its surface.
class TiltCard extends StatefulWidget {
  const TiltCard({super.key, required this.project, required this.index});

  final Project project;
  final int index;

  @override
  State<TiltCard> createState() => _TiltCardState();
}

class _TiltCardState extends State<TiltCard> {
  Offset _tilt = Offset.zero;
  Offset? _spot;

  void _onHover(PointerEvent event) {
    final size = context.size;
    if (size == null) return;
    final dx = event.localPosition.dx / size.width - 0.5;
    final dy = event.localPosition.dy / size.height - 0.5;
    setState(() {
      _tilt = Offset(dx, dy);
      _spot = event.localPosition;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = PaletteScope.of(context).palette;
    final project = widget.project;
    final accent = palette.colors[widget.index % 3];

    return MouseRegion(
      onHover: _onHover,
      onExit: (_) => setState(() {
        _tilt = Offset.zero;
        _spot = null;
      }),
      child: TweenAnimationBuilder<Offset>(
        tween: Tween<Offset>(end: _tilt),
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        builder: (context, tilt, child) => Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0015)
            ..rotateX(-tilt.dy * 0.25)
            ..rotateY(tilt.dx * 0.25),
          child: child,
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: LinearGradient(
              colors: [
                accent.o(_spot != null ? 0.7 : 0.25),
                Colors.white.o(0.06),
                palette.c.o(_spot != null ? 0.5 : 0.1),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: accent.o(_spot != null ? 0.3 : 0.08),
                blurRadius: 50,
                offset: const Offset(0, 24),
              ),
            ],
          ),
          padding: const EdgeInsets.all(1.2),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(25),
            child: Container(
              color: const Color(0xFF0D0D17),
              child: Stack(
                children: [
                  if (_spot != null)
                    Positioned(
                      left: _spot!.dx - 160,
                      top: _spot!.dy - 160,
                      child: IgnorePointer(
                        child: Container(
                          width: 320,
                          height: 320,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [accent.o(0.22), Colors.transparent],
                            ),
                          ),
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.all(28),
                    child: _CardContent(project: project, accent: accent),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CardContent extends StatelessWidget {
  const _CardContent({required this.project, required this.accent});

  final Project project;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(colors: [accent, accent.o(0.4)]),
                boxShadow: [BoxShadow(color: accent.o(0.4), blurRadius: 24)],
              ),
              child: Icon(project.icon, color: Colors.white, size: 28),
            ),
            const Spacer(),
            if (project.badge != null)
              Flexible(
                flex: 3,
                child: Text(
                  project.badge!,
                  textAlign: TextAlign.end,
                  style: mono(11.5, color: accent),
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
        Text(project.name, style: display(30)),
        const SizedBox(height: 6),
        Text(project.tagline, style: bodyText(14.5, height: 1.45)),
        const SizedBox(height: 20),
        for (final h in project.highlights)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 7),
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: accent),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(h, style: bodyText(14, color: kText.o(0.85), height: 1.45)),
                ),
              ],
            ),
          ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [for (final s in project.stack) TagChip(s)],
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final link in project.links) _LinkPill(link: link, accent: accent),
          ],
        ),
      ],
    );
  }
}

class _LinkPill extends StatefulWidget {
  const _LinkPill({required this.link, required this.accent});

  final ProjectLink link;
  final Color accent;

  @override
  State<_LinkPill> createState() => _LinkPillState();
}

class _LinkPillState extends State<_LinkPill> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: () => openLink(widget.link.url),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: _hover ? widget.accent : widget.accent.o(0.1),
            border: Border.all(color: widget.accent.o(0.6)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.link.icon,
                  size: 16, color: _hover ? kBg : widget.accent),
              const SizedBox(width: 8),
              Text(
                widget.link.label,
                style: bodyText(13.5,
                    color: _hover ? kBg : widget.accent,
                    weight: FontWeight.w600,
                    height: 1.2),
              ),
              const SizedBox(width: 6),
              AnimatedSlide(
                offset: Offset(_hover ? 0.3 : 0, 0),
                duration: const Duration(milliseconds: 200),
                child: Icon(Icons.arrow_outward_rounded,
                    size: 15, color: _hover ? kBg : widget.accent),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
