import 'package:flutter/material.dart';

import '../core/data.dart';
import '../core/palette.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../widgets/reveal.dart';

/// Skills presented the way a Flutter dev would: as a widget, typed out
/// line by line in an editor window.
class SkillsSection extends StatelessWidget {
  const SkillsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = PaletteScope.of(context).palette;
    final mobile = isMobile(context);
    final size = mobile ? 12.0 : 15.5;

    final keyword = mono(size, color: palette.c, weight: FontWeight.w600);
    final type = mono(size, color: palette.a, weight: FontWeight.w600);
    final plain = mono(size, color: kText.o(0.9));
    final prop = mono(size, color: palette.b);
    final str = mono(size, color: const Color(0xFFFFD580));
    final comment = mono(size, color: kMuted.o(0.7));

    List<TextSpan> list(List<String> items) {
      final spans = <TextSpan>[TextSpan(text: '[', style: plain)];
      for (var i = 0; i < items.length; i++) {
        spans.add(TextSpan(text: "'${items[i]}'", style: str));
        if (i < items.length - 1) spans.add(TextSpan(text: ', ', style: plain));
      }
      spans.add(TextSpan(text: '],', style: plain));
      return spans;
    }

    final lines = <List<TextSpan>>[
      [TextSpan(text: '// lib/me.dart — compiled with 2+ years of experience', style: comment)],
      [
        TextSpan(text: 'class ', style: keyword),
        TextSpan(text: 'MohammedNashat ', style: type),
        TextSpan(text: 'extends ', style: keyword),
        TextSpan(text: 'StatelessWidget ', style: type),
        TextSpan(text: '{', style: plain),
      ],
      [TextSpan(text: '  @override', style: comment)],
      [
        TextSpan(text: '  Widget ', style: type),
        TextSpan(text: 'build', style: prop),
        TextSpan(text: '(', style: plain),
        TextSpan(text: 'BuildContext ', style: type),
        TextSpan(text: 'context) {', style: plain),
      ],
      [
        TextSpan(text: '    return ', style: keyword),
        TextSpan(text: 'Developer', style: type),
        TextSpan(text: '(', style: plain),
      ],
      for (final branch in skillTree)
        [
          TextSpan(text: '      ${branch.name}: ', style: prop),
          ...list(branch.items),
        ],
      [
        TextSpan(text: '      shipsTo: ', style: prop),
        TextSpan(text: '[', style: plain),
        TextSpan(text: 'Platform', style: type),
        TextSpan(text: '.android, ', style: plain),
        TextSpan(text: 'Platform', style: type),
        TextSpan(text: '.iOS, ', style: plain),
        TextSpan(text: 'Platform', style: type),
        TextSpan(text: '.web],', style: plain),
      ],
      [TextSpan(text: '    );', style: plain)],
      [TextSpan(text: '  }', style: plain)],
      [TextSpan(text: '}', style: plain)],
    ];

    return Section(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(kicker: '// 03. the widget tree', title: "How I'm built."),
          const SizedBox(height: 50),
          Reveal(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF0B0B13),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.o(0.08)),
                boxShadow: [
                  BoxShadow(color: palette.b.o(0.18), blurRadius: 60, offset: const Offset(0, 30)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _EditorBar(mobile: mobile),
                  Padding(
                    padding: EdgeInsets.all(mobile ? 14 : 28),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var i = 0; i < lines.length; i++)
                            Reveal(
                              delay: Duration(milliseconds: 90 * i),
                              offset: const Offset(-24, 0),
                              duration: const Duration(milliseconds: 500),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: mobile ? 26 : 40,
                                    child: Text(
                                      '${i + 1}',
                                      style: mono(size, color: kMuted.o(0.35)),
                                    ),
                                  ),
                                  Text.rich(TextSpan(children: lines[i])),
                                  if (i == lines.length - 1) const _BlinkCursor(),
                                ],
                              ),
                            ),
                        ],
                      ),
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

class _EditorBar extends StatelessWidget {
  const _EditorBar({required this.mobile});
  final bool mobile;

  @override
  Widget build(BuildContext context) {
    final palette = PaletteScope.of(context).palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.white.o(0.06))),
      ),
      child: Row(
        children: [
          for (final c in const [Color(0xFFFF5F57), Color(0xFFFEBC2E), Color(0xFF28C840)])
            Container(
              margin: const EdgeInsets.only(right: 8),
              width: 12,
              height: 12,
              decoration: BoxDecoration(shape: BoxShape.circle, color: c),
            ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.o(0.05),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text('me.dart', style: mono(12, color: kText.o(0.8))),
          ),
          const Spacer(),
          if (!mobile) Text('Dart · UTF-8', style: mono(12, color: palette.a.o(0.8))),
        ],
      ),
    );
  }
}

class _BlinkCursor extends StatefulWidget {
  const _BlinkCursor();

  @override
  State<_BlinkCursor> createState() => _BlinkCursorState();
}

class _BlinkCursorState extends State<_BlinkCursor>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = PaletteScope.of(context).palette;
    return FadeTransition(
      opacity: _controller,
      child: Container(
        margin: const EdgeInsets.only(left: 4),
        width: 9,
        height: 18,
        color: palette.a,
      ),
    );
  }
}
