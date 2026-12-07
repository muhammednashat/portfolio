import 'package:flutter/material.dart';

import '../core/data.dart';
import '../core/palette.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../widgets/reveal.dart';

class StatsSection extends StatelessWidget {
  const StatsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final mobile = isMobile(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: mobile ? 20 : 40, vertical: 20),
          child: LayoutBuilder(builder: (context, constraints) {
            final columns = constraints.maxWidth > 900 ? 4 : 2;
            const gap = 18.0;
            final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (var i = 0; i < stats.length; i++)
                  SizedBox(
                    width: width,
                    child: _StatCard(stat: stats[i], delay: Duration(milliseconds: 120 * i)),
                  ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.stat, required this.delay});

  final Stat stat;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final palette = PaletteScope.of(context).palette;
    final mobile = isMobile(context);
    return Reveal(
      delay: delay,
      duration: const Duration(milliseconds: 1600),
      offset: const Offset(0, 30),
      builder: (context, t) {
        final value = (stat.value * t).toStringAsFixed(stat.decimals);
        return GlassCard(
          padding: EdgeInsets.all(mobile ? 18 : 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(stat.icon, color: palette.a, size: 26),
              const SizedBox(height: 14),
              FlowingGradientText(
                '$value${stat.suffix}',
                style: display(mobile ? 34 : 48, height: 1),
              ),
              const SizedBox(height: 6),
              Text(stat.label, style: bodyText(mobile ? 12.5 : 14, height: 1.35)),
            ],
          ),
        );
      },
    );
  }
}
