import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import 'core/palette.dart';
import 'core/theme.dart';
import 'sections/contact.dart';
import 'sections/experience.dart';
import 'sections/hero.dart';
import 'sections/projects.dart';
import 'sections/skills.dart';
import 'sections/stats.dart';
import 'widgets/particle_field.dart';
import 'widgets/reveal.dart';

class PortfolioPage extends StatefulWidget {
  const PortfolioPage({super.key});

  @override
  State<PortfolioPage> createState() => _PortfolioPageState();
}

class _PortfolioPageState extends State<PortfolioPage>
    with SingleTickerProviderStateMixin {
  final _scroll = ScrollController();
  final _mouse = ValueNotifier<Offset?>(null);

  final _workKey = GlobalKey();
  final _experienceKey = GlobalKey();
  final _skillsKey = GlobalKey();
  final _contactKey = GlobalKey();

  int _paletteIndex = 0;
  int _reloadCount = 0;
  bool _introVisible = true;
  bool _introMounted = true;
  bool _toastVisible = false;
  Timer? _toastTimer;

  late final AnimationController _flash = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  Palette get _palette => palettes[_paletteIndex];

  void _hotReload() {
    setState(() {
      _paletteIndex = (_paletteIndex + 1) % palettes.length;
      _reloadCount++;
      _toastVisible = true;
    });
    _flash.forward(from: 0);
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(milliseconds: 2600), () {
      if (mounted) setState(() => _toastVisible = false);
    });
  }

  void _closeIntro() {
    if (!_introVisible) return;
    setState(() => _introVisible = false);
    Timer(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _introMounted = false);
    });
  }

  void _goTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 1000),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    _flash.dispose();
    _scroll.dispose();
    _mouse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PaletteScope(
      palette: _palette,
      onHotReload: _hotReload,
      mouse: _mouse,
      child: Scaffold(
        backgroundColor: kBg,
        body: Listener(
          onPointerHover: (e) => _mouse.value = e.position,
          onPointerMove: (e) => _mouse.value = e.position,
          child: MouseRegion(
            onExit: (_) => _mouse.value = null,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ParticleField(mouse: _mouse, palette: _palette),
                ),
                _CursorGlow(mouse: _mouse, color: _palette.b),
                Positioned.fill(
                  child: AnimatedOpacity(
                    opacity: _introVisible ? 0 : 1,
                    duration: const Duration(milliseconds: 700),
                    child: RevealScope(
                      controller: _scroll,
                      child: _introVisible
                          ? const SizedBox.shrink()
                          : SingleChildScrollView(
                              controller: _scroll,
                              child: Column(
                                children: [
                                  HeroSection(onViewWork: () => _goTo(_workKey)),
                                  const StatsSection(),
                                  ProjectsSection(key: _workKey),
                                  ExperienceSection(key: _experienceKey),
                                  SkillsSection(key: _skillsKey),
                                  ContactSection(key: _contactKey),
                                ],
                              ),
                            ),
                    ),
                  ),
                ),
                if (!_introVisible)
                  _NavBar(
                    scroll: _scroll,
                    onTop: () => _scroll.animateTo(0,
                        duration: const Duration(milliseconds: 900),
                        curve: Curves.easeInOutCubic),
                    items: {
                      'Work': () => _goTo(_workKey),
                      'Experience': () => _goTo(_experienceKey),
                      'Skills': () => _goTo(_skillsKey),
                      'Contact': () => _goTo(_contactKey),
                    },
                  ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: _HotReloadFlash(animation: _flash, seed: _reloadCount),
                  ),
                ),
                _ReloadToast(
                  visible: _toastVisible,
                  paletteName: _palette.name,
                  count: _reloadCount,
                ),
                if (_introMounted)
                  Positioned.fill(
                    child: AnimatedOpacity(
                      opacity: _introVisible ? 1 : 0,
                      duration: const Duration(milliseconds: 600),
                      child: _TerminalIntro(onDone: _closeIntro),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CursorGlow extends StatelessWidget {
  const _CursorGlow({required this.mouse, required this.color});

  final ValueNotifier<Offset?> mouse;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: ValueListenableBuilder<Offset?>(
          valueListenable: mouse,
          builder: (context, m, _) {
            if (m == null) return const SizedBox.shrink();
            return Stack(children: [
              Positioned(
                left: m.dx - 220,
                top: m.dy - 220,
                child: Container(
                  width: 440,
                  height: 440,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [color.o(0.16), color.o(0.0)],
                    ),
                  ),
                ),
              ),
            ]);
          },
        ),
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.scroll, required this.items, required this.onTop});

  final ScrollController scroll;
  final Map<String, VoidCallback> items;
  final VoidCallback onTop;

  @override
  Widget build(BuildContext context) {
    final scope = PaletteScope.of(context);
    final mobile = isMobile(context);
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: AnimatedBuilder(
        animation: scroll,
        builder: (context, _) {
          final offset = scroll.hasClients ? scroll.offset : 0.0;
          final solid = (offset / 120).clamp(0.0, 1.0).toDouble();
          return Container(
            padding: EdgeInsets.symmetric(horizontal: mobile ? 18 : 40, vertical: 16),
            decoration: BoxDecoration(
              color: kBg.o(0.85 * solid),
              border: Border(
                bottom: BorderSide(color: Colors.white.o(0.06 * solid)),
              ),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: onTop,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: ShaderMask(
                      blendMode: BlendMode.srcIn,
                      shaderCallback: (b) => scope.palette.gradient().createShader(b),
                      child: Text('MN.', style: display(26)),
                    ),
                  ),
                ),
                const Spacer(),
                if (!mobile)
                  for (final entry in items.entries)
                    _NavLink(label: entry.key, onTap: entry.value),
                const SizedBox(width: 8),
                Tooltip(
                  message: 'Hot Reload — swap the colour scheme',
                  child: IconButton(
                    onPressed: scope.onHotReload,
                    icon: Icon(Icons.bolt_rounded, color: scope.palette.a),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _NavLink extends StatefulWidget {
  const _NavLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final palette = PaletteScope.of(context).palette;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(widget.label,
                  style: bodyText(14.5,
                      color: _hover ? kText : kMuted,
                      weight: FontWeight.w500,
                      height: 1.2)),
              const SizedBox(height: 4),
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                height: 2,
                width: _hover ? 24 : 0,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  gradient: palette.gradient(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// White wash + glitchy colour bars when the palette is hot-reloaded.
class _HotReloadFlash extends StatelessWidget {
  const _HotReloadFlash({required this.animation, required this.seed});

  final Animation<double> animation;
  final int seed;

  @override
  Widget build(BuildContext context) {
    final palette = PaletteScope.of(context).palette;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final v = animation.value;
        if (v == 0 || v == 1) return const SizedBox.shrink();
        return CustomPaint(
          painter: _GlitchPainter(progress: v, seed: seed, colors: palette.colors),
        );
      },
    );
  }
}

class _GlitchPainter extends CustomPainter {
  _GlitchPainter({required this.progress, required this.seed, required this.colors});

  final double progress;
  final int seed;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final strength = sin(progress * pi);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = Colors.white.o(0.12 * strength),
    );
    if (progress > 0.6) return;
    final random = Random(seed * 1000 + (progress * 12).floor());
    final paint = Paint();
    for (var i = 0; i < 9; i++) {
      final y = random.nextDouble() * size.height;
      final h = 2 + random.nextDouble() * 18;
      final x = (random.nextDouble() - 0.5) * 80;
      paint.color = colors[i % 3].o(0.35 * strength);
      canvas.drawRect(Rect.fromLTWH(x, y, size.width, h), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GlitchPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _ReloadToast extends StatelessWidget {
  const _ReloadToast({
    required this.visible,
    required this.paletteName,
    required this.count,
  });

  final bool visible;
  final String paletteName;
  final int count;

  @override
  Widget build(BuildContext context) {
    final palette = PaletteScope.of(context).palette;
    final ms = 180 + (count * 37) % 160;
    return Positioned(
      left: 0,
      right: 0,
      bottom: 28,
      child: IgnorePointer(
        child: Center(
          child: AnimatedSlide(
            offset: visible ? Offset.zero : const Offset(0, 1.5),
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutBack,
            child: AnimatedOpacity(
              opacity: visible ? 1 : 0,
              duration: const Duration(milliseconds: 250),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF111119),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: palette.a.o(0.6)),
                  boxShadow: [BoxShadow(color: palette.b.o(0.35), blurRadius: 30)],
                ),
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(text: 'Performing hot reload… ', style: mono(12.5, color: kMuted)),
                    TextSpan(
                      text: 'Reloaded in ${ms}ms',
                      style: mono(12.5, color: palette.a, weight: FontWeight.w700),
                    ),
                    TextSpan(text: '  →  theme: $paletteName', style: mono(12.5, color: kText)),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens the site like a `flutter run` session.
class _TerminalIntro extends StatefulWidget {
  const _TerminalIntro({required this.onDone});

  final VoidCallback onDone;

  @override
  State<_TerminalIntro> createState() => _TerminalIntroState();
}

class _TerminalIntroState extends State<_TerminalIntro> {
  static const _lines = [
    r'$ flutter run -d portfolio --release',
    'Launching lib/main.dart on Chrome...',
    'Resolving dependencies: experience, creativity, coffee',
    'Compiling Mohammed Nashat for the web...',
    '[OK] Built build/web (2+ years, 3 shipped apps)',
    'Ready. Press any key, or wait...',
  ];

  int _shown = 0;
  final _timers = <Timer>[];

  @override
  void initState() {
    super.initState();
    for (var i = 0; i < _lines.length; i++) {
      _timers.add(Timer(Duration(milliseconds: 250 + i * 330), () {
        if (mounted) setState(() => _shown = i + 1);
      }));
    }
    _timers.add(Timer(Duration(milliseconds: 250 + _lines.length * 330 + 500), widget.onDone));
  }

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = PaletteScope.of(context).palette;
    final mobile = isMobile(context);
    return GestureDetector(
      onTap: widget.onDone,
      behavior: HitTestBehavior.opaque,
      child: Focus(
        autofocus: true,
        onKeyEvent: (_, __) {
          widget.onDone();
          return KeyEventResult.handled;
        },
        child: Container(
          color: kBg,
          alignment: Alignment.center,
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < _shown; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      _lines[i],
                      style: mono(
                        mobile ? 12.5 : 15,
                        color: i == 0
                            ? palette.a
                            : _lines[i].startsWith('[OK]')
                                ? const Color(0xFF00E676)
                                : kText.o(0.8),
                      ),
                    ),
                  ),
                if (_shown < _lines.length)
                  Container(width: 10, height: 18, color: palette.a),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
