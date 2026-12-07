import 'package:flutter/material.dart';

import '../core/data.dart';
import '../core/links.dart';
import '../core/palette.dart';
import '../core/theme.dart';
import '../widgets/buttons.dart';
import '../widgets/common.dart';
import '../widgets/reveal.dart';

class ExperienceSection extends StatelessWidget {
  const ExperienceSection({super.key});

  static const _bullets = [
    'Built and launched three Flutter apps — Customer, Vendor and Delivery — for one food-delivery ecosystem.',
    'Designed new features with Clean Architecture and SOLID so the codebase scales with the business.',
    'Own the release process: production builds and publishing to Google Play and the App Store.',
    'Work daily with backend, UI/UX, QA and product to ship on schedule.',
  ];

  @override
  Widget build(BuildContext context) {
    final mobile = isMobile(context);
    final palette = PaletteScope.of(context).palette;

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            Text('Mid-Level Flutter Developer', style: display(mobile ? 24 : 30)),
            const TagChip('01/2026 — Present', highlight: true),
          ],
        ),
        const SizedBox(height: 6),
        Text('@ Gazzer · Food & grocery delivery',
            style: mono(14, color: palette.a)),
        const SizedBox(height: 24),
        for (var i = 0; i < _bullets.length; i++)
          Reveal(
            delay: Duration(milliseconds: 100 * i),
            offset: const Offset(-30, 0),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('→ ', style: bodyText(16, color: palette.a, height: 1.5)),
                  Expanded(
                    child: Text(_bullets[i],
                        style: bodyText(15.5, color: kText.o(0.82), height: 1.5)),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 18),
        const _ImpactBar(label: 'Fewer reported issues', percent: 35),
        const SizedBox(height: 18),
        const _ImpactBar(label: 'Faster screens & loading', percent: 30),
        const SizedBox(height: 32),
        GlowButton(
          label: 'See it on Google Play',
          icon: Icons.play_arrow_rounded,
          onTap: () => openLink(Profile.gazzerPlay),
        ),
      ],
    );

    const apps = [
      _AppTile(
        icon: Icons.person_rounded,
        title: 'Customer',
        subtitle: 'Browse, order and track deliveries in real time.',
        index: 0,
      ),
      _AppTile(
        icon: Icons.storefront_rounded,
        title: 'Vendor',
        subtitle: 'Shops manage menus, stock and incoming orders.',
        index: 1,
      ),
      _AppTile(
        icon: Icons.delivery_dining_rounded,
        title: 'Delivery',
        subtitle: 'Couriers accept, navigate and complete trips.',
        index: 2,
      ),
    ];

    return Section(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(kicker: '// 02. experience', title: 'Shipped to production.'),
          const SizedBox(height: 50),
          Reveal(
            child: GlassCard(
              padding: EdgeInsets.all(mobile ? 22 : 40),
              radius: 30,
              child: mobile
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        details,
                        const SizedBox(height: 30),
                        for (final a in apps)
                          Padding(padding: const EdgeInsets.only(bottom: 14), child: a),
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 6, child: details),
                        const SizedBox(width: 40),
                        Expanded(
                          flex: 4,
                          child: Column(
                            children: [
                              for (final a in apps)
                                Padding(
                                    padding: const EdgeInsets.only(bottom: 16), child: a),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AppTile extends StatefulWidget {
  const _AppTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.index,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final int index;

  @override
  State<_AppTile> createState() => _AppTileState();
}

class _AppTileState extends State<_AppTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final palette = PaletteScope.of(context).palette;
    final accent = palette.colors[widget.index];
    return Reveal(
      delay: Duration(milliseconds: 200 + widget.index * 150),
      offset: const Offset(40, 0),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          transform: Matrix4.translationValues(_hover ? -8 : 0, 0, 0),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: _hover ? accent.o(0.12) : Colors.white.o(0.03),
            border: Border.all(color: _hover ? accent : Colors.white.o(0.08)),
          ),
          child: Row(
            children: [
              AnimatedRotation(
                turns: _hover ? -0.04 : 0,
                duration: const Duration(milliseconds: 250),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: LinearGradient(colors: [accent, accent.o(0.4)]),
                  ),
                  child: Icon(widget.icon, color: Colors.white),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${widget.title} App', style: display(19)),
                    const SizedBox(height: 4),
                    Text(widget.subtitle, style: bodyText(13.5, height: 1.4)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImpactBar extends StatelessWidget {
  const _ImpactBar({required this.label, required this.percent});

  final String label;
  final int percent;

  @override
  Widget build(BuildContext context) {
    final palette = PaletteScope.of(context).palette;
    return Reveal(
      duration: const Duration(milliseconds: 1500),
      offset: Offset.zero,
      builder: (context, t) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(label, style: bodyText(14, color: kText.o(0.85)))),
              Text('${(percent * t).round()}%',
                  style: mono(14, color: palette.a, weight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            height: 8,
            decoration: BoxDecoration(
              color: Colors.white.o(0.06),
              borderRadius: BorderRadius.circular(8),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: (percent / 100 * t).clamp(0.0, 1.0).toDouble(),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: palette.gradient(),
                  boxShadow: [BoxShadow(color: palette.b.o(0.6), blurRadius: 12)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
