import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../core/palette.dart';
import '../core/theme.dart';

/// A floating 3D phone that tilts towards the pointer, cycles through the
/// three Gazzer apps, and has the tech stack orbiting around it.
class PhoneStage extends StatefulWidget {
  const PhoneStage({super.key});

  static const stageSize = Size(540, 660);

  @override
  State<PhoneStage> createState() => _PhoneStageState();
}

class _PhoneStageState extends State<PhoneStage> with TickerProviderStateMixin {
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat();
  late final AnimationController _orbit = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 28),
  )..repeat();

  static const _orbitChips = ['Dart', 'Bloc', 'Riverpod', 'Firebase', 'GraphQL', 'REST'];

  @override
  void dispose() {
    _float.dispose();
    _orbit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = PaletteScope.of(context);
    final palette = scope.palette;
    final screen = MediaQuery.sizeOf(context);
    const size = PhoneStage.stageSize;

    return SizedBox(
      width: size.width,
      height: size.height,
      child: AnimatedBuilder(
        animation: Listenable.merge([_float, _orbit, scope.mouse]),
        builder: (context, _) {
          final mouse = scope.mouse.value;
          final dx = mouse == null ? 0.0 : (mouse.dx / screen.width - 0.5);
          final dy = mouse == null ? 0.0 : (mouse.dy / screen.height - 0.5);
          final floatY = sin(_float.value * pi * 2) * 12;

          final chips = <_OrbitChip>[];
          for (var i = 0; i < _orbitChips.length; i++) {
            final angle = _orbit.value * pi * 2 + i * (pi * 2 / _orbitChips.length);
            final x = cos(angle) * 235;
            final y = sin(angle) * 80;
            final depth = (sin(angle) + 1) / 2; // 0 = back, 1 = front
            chips.add(_OrbitChip(
              label: _orbitChips[i],
              color: palette.colors[i % 3],
              offset: Offset(size.width / 2 + x, size.height / 2 + y + 40),
              depth: depth,
            ));
          }
          final back = chips.where((c) => c.depth < 0.5).toList();
          final front = chips.where((c) => c.depth >= 0.5).toList();

          return Stack(
            clipBehavior: Clip.none,
            children: [
              // Soft glow under the phone.
              Positioned(
                left: size.width / 2 - 190,
                top: size.height / 2 - 190,
                child: Container(
                  width: 380,
                  height: 380,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [palette.b.o(0.35), Colors.transparent],
                    ),
                  ),
                ),
              ),
              ...back,
              Positioned(
                left: size.width / 2 - 140,
                top: size.height / 2 - 285 + floatY,
                child: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.0012)
                    ..rotateY(dx * 0.6)
                    ..rotateX(-dy * 0.45),
                  child: const _Phone(),
                ),
              ),
              ...front,
            ],
          );
        },
      ),
    );
  }
}

class _OrbitChip extends StatelessWidget {
  const _OrbitChip({
    required this.label,
    required this.color,
    required this.offset,
    required this.depth,
  });

  final String label;
  final Color color;
  final Offset offset;
  final double depth;

  @override
  Widget build(BuildContext context) {
    final scale = 0.75 + depth * 0.35;
    return Positioned(
      left: offset.dx - 50,
      top: offset.dy - 18,
      child: Opacity(
        opacity: 0.35 + depth * 0.65,
        child: Transform.scale(
          scale: scale,
          child: Container(
            width: 100,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: kSurface.o(0.9),
              borderRadius: BorderRadius.circular(100),
              border: Border.all(color: color.o(0.7)),
              boxShadow: [BoxShadow(color: color.o(0.35), blurRadius: 18)],
            ),
            child: Text(label, style: mono(13, color: color, weight: FontWeight.w700)),
          ),
        ),
      ),
    );
  }
}

class _Phone extends StatefulWidget {
  const _Phone();

  @override
  State<_Phone> createState() => _PhoneState();
}

class _PhoneState extends State<_Phone> {
  int _index = 0;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 2800), (_) {
      if (mounted) setState(() => _index = (_index + 1) % 3);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = PaletteScope.of(context).palette;
    return Container(
      width: 280,
      height: 570,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(46),
        gradient: LinearGradient(
          colors: [const Color(0xFF2A2A3A), const Color(0xFF0E0E16), palette.b.o(0.4)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(color: palette.b.o(0.35), blurRadius: 60, offset: const Offset(0, 30)),
          BoxShadow(color: Colors.black.o(0.6), blurRadius: 30, offset: const Offset(0, 20)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(36),
        child: Container(
          color: const Color(0xFF0B0B14),
          child: Stack(
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 600),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.25, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: _MiniApp(key: ValueKey(_index), variant: _index),
              ),
              // Dynamic island.
              Align(
                alignment: Alignment.topCenter,
                child: Container(
                  margin: const EdgeInsets.only(top: 10),
                  width: 90,
                  height: 26,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Stylised, hand-drawn take on the Customer / Vendor / Delivery apps.
class _MiniApp extends StatelessWidget {
  const _MiniApp({super.key, required this.variant});

  final int variant;

  static const _titles = ['Customer', 'Vendor', 'Delivery'];
  static const _icons = [
    Icons.person_rounded,
    Icons.storefront_rounded,
    Icons.delivery_dining_rounded,
  ];
  static const _status = ['Order on the way', 'New order received', 'Pickup in 4 min'];

  @override
  Widget build(BuildContext context) {
    final palette = PaletteScope.of(context).palette;
    final accent = palette.colors[variant];

    Widget bar(double width, {double opacity = 0.12}) => Container(
          width: width,
          height: 8,
          decoration: BoxDecoration(
            color: Colors.white.o(opacity),
            borderRadius: BorderRadius.circular(8),
          ),
        );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 48, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(colors: [accent, accent.o(0.5)]),
                ),
                child: Icon(_icons[variant], color: Colors.white, size: 20),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Gazzer', style: display(16, height: 1.1)),
                  Text(_titles[variant], style: mono(11, color: accent)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white.o(0.06),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(children: [
              Icon(Icons.search_rounded, size: 16, color: kMuted.o(0.8)),
              const SizedBox(width: 8),
              bar(110),
            ]),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(4, (i) {
              return Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: i == 0 ? accent.o(0.25) : Colors.white.o(0.05),
                  border: Border.all(color: i == 0 ? accent.o(0.6) : Colors.transparent),
                ),
                child: Icon(
                  const [
                    Icons.lunch_dining_rounded,
                    Icons.local_grocery_store_rounded,
                    Icons.local_pharmacy_rounded,
                    Icons.bakery_dining_rounded,
                  ][i],
                  size: 22,
                  color: i == 0 ? accent : kMuted,
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          ...List.generate(3, (i) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.o(0.04),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      gradient: LinearGradient(
                        colors: [
                          palette.colors[(variant + i) % 3].o(0.6),
                          palette.colors[(variant + i + 1) % 3].o(0.3),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        bar(100 - i * 14.0, opacity: 0.22),
                        const SizedBox(height: 8),
                        bar(60 + i * 10.0),
                      ],
                    ),
                  ),
                  Text('\$${(12 + i * 7 + variant * 3)}', style: mono(11, color: kText)),
                ],
              ),
            );
          }),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: LinearGradient(colors: [accent.o(0.35), accent.o(0.1)]),
              border: Border.all(color: accent.o(0.6)),
            ),
            child: Row(children: [
              Icon(Icons.notifications_active_rounded, size: 16, color: accent),
              const SizedBox(width: 8),
              Text(_status[variant], style: bodyText(12, color: kText, height: 1.2)),
            ]),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Icon(Icons.home_rounded, color: accent, size: 22),
              Icon(Icons.receipt_long_rounded, color: kMuted.o(0.7), size: 22),
              Icon(Icons.favorite_rounded, color: kMuted.o(0.7), size: 22),
              Icon(Icons.person_outline_rounded, color: kMuted.o(0.7), size: 22),
            ],
          ),
        ],
      ),
    );
  }
}
