import 'dart:async';

import 'package:flutter/material.dart';

import '../core/data.dart';
import '../core/links.dart';
import '../core/palette.dart';
import '../core/theme.dart';
import '../widgets/buttons.dart';
import '../widgets/common.dart';
import '../widgets/reveal.dart';
import 'phone_mockup.dart';

class HeroSection extends StatelessWidget {
  const HeroSection({super.key, required this.onViewWork});

  final VoidCallback onViewWork;

  @override
  Widget build(BuildContext context) {
    final mobile = isMobile(context);
    final screen = MediaQuery.sizeOf(context);
    final scope = PaletteScope.of(context);

    final intro = Column(
      crossAxisAlignment:
          mobile ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Reveal(
          delay: const Duration(milliseconds: 120),
          child: Text("Hi, I'm",
              style: display(mobile ? 22 : 28, color: kMuted, weight: FontWeight.w500)),
        ),
        const SizedBox(height: 6),
        Reveal(
          delay: const Duration(milliseconds: 220),
          child: FlowingGradientText(
            Profile.name,
            style: display(mobile ? 50 : 84, height: 0.98),
            textAlign: mobile ? TextAlign.center : TextAlign.start,
          ),
        ),
        const SizedBox(height: 18),
        Reveal(
          delay: const Duration(milliseconds: 340),
          child: Typewriter(
            phrases: heroPhrases,
            style: display(mobile ? 20 : 28, color: kText, weight: FontWeight.w500),
            textAlign: mobile ? TextAlign.center : TextAlign.start,
          ),
        ),
        const SizedBox(height: 22),
        Reveal(
          delay: const Duration(milliseconds: 440),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Text(
              'Flutter developer with 2+ years shipping cross-platform apps. '
              'I build fast, maintainable products with Clean Architecture — '
              'and I take them all the way to the stores.',
              textAlign: mobile ? TextAlign.center : TextAlign.start,
              style: bodyText(mobile ? 15 : 17),
            ),
          ),
        ),
        const SizedBox(height: 34),
        Reveal(
          delay: const Duration(milliseconds: 540),
          child: Wrap(
            alignment: mobile ? WrapAlignment.center : WrapAlignment.start,
            spacing: 14,
            runSpacing: 14,
            children: [
              GlowButton(
                label: 'View my work',
                icon: Icons.arrow_downward_rounded,
                onTap: onViewWork,
              ),
              GlowButton(
                label: 'Download CV',
                icon: Icons.description_outlined,
                primary: false,
                onTap: () => openLink(Profile.cv),
              ),
              GlowButton(
                label: 'Hot Reload',
                icon: Icons.bolt_rounded,
                primary: false,
                onTap: scope.onHotReload,
              ),
            ],
          ),
        ),
      ],
    );

    const stage = PhoneStage.stageSize;
    final phoneWidth = (screen.width - 40).clamp(260.0, stage.width).toDouble();
    final phone = mobile
        ? SizedBox(
            width: phoneWidth,
            height: phoneWidth * stage.height / stage.width,
            child: const FittedBox(child: PhoneStage()),
          )
        : const FittedBox(child: PhoneStage());

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: screen.height),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
                mobile ? 20 : 40, mobile ? 110 : 120, mobile ? 20 : 40, 40),
            child: mobile
                ? Column(children: [intro, const SizedBox(height: 30), phone])
                : Row(
                    children: [
                      Expanded(flex: 11, child: intro),
                      const SizedBox(width: 20),
                      Expanded(
                        flex: 9,
                        child: SizedBox(height: stage.height * 0.95, child: phone),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Types, holds, deletes and moves to the next phrase — forever.
class Typewriter extends StatefulWidget {
  const Typewriter({
    super.key,
    required this.phrases,
    required this.style,
    this.textAlign = TextAlign.start,
  });

  final List<String> phrases;
  final TextStyle style;
  final TextAlign textAlign;

  @override
  State<Typewriter> createState() => _TypewriterState();
}

class _TypewriterState extends State<Typewriter>
    with SingleTickerProviderStateMixin {
  int _phrase = 0;
  int _chars = 0;
  bool _deleting = false;
  int _hold = 0;
  late final Timer _timer;
  late final AnimationController _caret = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 55), (_) => _step());
  }

  void _step() {
    if (!mounted) return;
    final text = widget.phrases[_phrase];
    setState(() {
      if (_hold > 0) {
        _hold--;
      } else if (!_deleting) {
        if (_chars < text.length) {
          _chars++;
        } else {
          _deleting = true;
          _hold = 30; // ~1.6s pause on the full phrase
        }
      } else {
        if (_chars > 0) {
          _chars--;
        } else {
          _deleting = false;
          _phrase = (_phrase + 1) % widget.phrases.length;
          _hold = 6;
        }
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _caret.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = PaletteScope.of(context).palette;
    final visible = widget.phrases[_phrase].substring(0, _chars);
    return AnimatedBuilder(
      animation: _caret,
      builder: (context, _) => Text.rich(
        TextSpan(children: [
          TextSpan(text: visible, style: widget.style),
          TextSpan(
            text: '|',
            style: widget.style.copyWith(color: palette.a.o(_caret.value)),
          ),
        ]),
        textAlign: widget.textAlign,
      ),
    );
  }
}
