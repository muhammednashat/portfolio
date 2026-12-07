import 'package:flutter/material.dart';

import '../core/data.dart';
import '../core/links.dart';
import '../core/palette.dart';
import '../core/theme.dart';
import '../widgets/buttons.dart';
import '../widgets/common.dart';
import '../widgets/reveal.dart';

class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  @override
  Widget build(BuildContext context) {
    final mobile = isMobile(context);
    final scope = PaletteScope.of(context);

    return Section(
      child: Column(
        children: [
          Reveal(
            child: Text('// 04. what\'s next', style: mono(14, color: scope.palette.a)),
          ),
          const SizedBox(height: 20),
          Reveal(
            delay: const Duration(milliseconds: 120),
            child: FlowingGradientText(
              "Let's build something\npeople actually download.",
              style: display(mobile ? 38 : 68, height: 1.05),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 22),
          Reveal(
            delay: const Duration(milliseconds: 240),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Text(
                'Have a Flutter app or a team that needs one? '
                "Let's talk. I reply fast — usually the same day.",
                textAlign: TextAlign.center,
                style: bodyText(mobile ? 15 : 17),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Reveal(
            delay: const Duration(milliseconds: 360),
            child: Magnetic(
              child: GlowButton(
                label: 'Say hello',
                icon: Icons.waving_hand_rounded,
                onTap: () => openLink('mailto:${Profile.email}'),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Reveal(
            delay: const Duration(milliseconds: 460),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: const [
                _Social(icon: Icons.work_outline_rounded, label: 'LinkedIn', url: Profile.linkedin),
                _Social(icon: Icons.code_rounded, label: 'GitHub', url: Profile.github),
                _Social(icon: Icons.chat_bubble_outline_rounded, label: 'WhatsApp', url: Profile.whatsapp),
                _Social(icon: Icons.mail_outline_rounded, label: Profile.email, url: 'mailto:${Profile.email}'),
                _Social(icon: Icons.description_outlined, label: 'CV', url: Profile.cv),
              ],
            ),
          ),
          SizedBox(height: mobile ? 70 : 110),
          Divider(color: Colors.white.o(0.08)),
          const SizedBox(height: 22),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Text('Designed & built with Flutter Web by ${Profile.name}',
                  style: mono(12.5, color: kMuted.o(0.8))),
              Text('·', style: mono(12.5, color: kMuted.o(0.5))),
              GestureDetector(
                onTap: scope.onHotReload,
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.bolt_rounded, size: 15, color: scope.palette.a),
                      Text('try Hot Reload', style: mono(12.5, color: scope.palette.a)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Social extends StatefulWidget {
  const _Social({required this.icon, required this.label, required this.url});

  final IconData icon;
  final String label;
  final String url;

  @override
  State<_Social> createState() => _SocialState();
}

class _SocialState extends State<_Social> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final palette = PaletteScope.of(context).palette;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: () => openLink(widget.url),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: Matrix4.translationValues(0, _hover ? -4 : 0, 0),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: _hover ? palette.a.o(0.12) : Colors.white.o(0.03),
            border: Border.all(color: _hover ? palette.a : Colors.white.o(0.1)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, size: 17, color: _hover ? palette.a : kText.o(0.8)),
              const SizedBox(width: 8),
              Text(widget.label,
                  style: bodyText(13.5,
                      color: _hover ? palette.a : kText.o(0.85), height: 1.2)),
            ],
          ),
        ),
      ),
    );
  }
}
