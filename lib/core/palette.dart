import 'package:flutter/material.dart';

/// A colour scheme the whole site is painted with.
/// Pressing "Hot Reload" swaps to the next one.
class Palette {
  const Palette(this.name, this.a, this.b, this.c);

  final String name;
  final Color a;
  final Color b;
  final Color c;

  List<Color> get colors => [a, b, c];

  LinearGradient gradient({
    Alignment begin = Alignment.topLeft,
    Alignment end = Alignment.bottomRight,
  }) =>
      LinearGradient(colors: colors, begin: begin, end: end);
}

const palettes = <Palette>[
  Palette('Flutter Blue', Color(0xFF00E5FF), Color(0xFF2979FF), Color(0xFF7C4DFF)),
  Palette('Sunset', Color(0xFFFFB300), Color(0xFFFF4D6D), Color(0xFFC51162)),
  Palette('Matrix', Color(0xFF00E676), Color(0xFF1DE9B6), Color(0xFF00B0FF)),
  Palette('Neon', Color(0xFFFF4DFF), Color(0xFF8C52FF), Color(0xFF00E5FF)),
];

class PaletteScope extends InheritedWidget {
  const PaletteScope({
    super.key,
    required this.palette,
    required this.onHotReload,
    required this.mouse,
    required super.child,
  });

  final Palette palette;
  final VoidCallback onHotReload;

  /// Global pointer position (null when the pointer left the window).
  final ValueNotifier<Offset?> mouse;

  static PaletteScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PaletteScope>()!;

  @override
  bool updateShouldNotify(PaletteScope oldWidget) =>
      oldWidget.palette != palette || oldWidget.mouse != mouse;
}
