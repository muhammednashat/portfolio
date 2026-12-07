import 'dart:async';

import 'package:flutter/material.dart';

/// Gives every [Reveal] below it access to the page's scroll position.
class RevealScope extends InheritedWidget {
  const RevealScope({super.key, required this.controller, required super.child});

  final ScrollController controller;

  static ScrollController? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<RevealScope>()?.controller;

  @override
  bool updateShouldNotify(RevealScope oldWidget) =>
      oldWidget.controller != controller;
}

typedef RevealBuilder = Widget Function(BuildContext context, double t);

/// Fades + slides its child in the first time it scrolls into view.
/// Use [builder] to drive custom animations with the 0..1 progress value.
class Reveal extends StatefulWidget {
  const Reveal({
    super.key,
    this.child,
    this.builder,
    this.delay = Duration.zero,
    this.offset = const Offset(0, 40),
    this.duration = const Duration(milliseconds: 800),
  }) : assert(child != null || builder != null);

  final Widget? child;
  final RevealBuilder? builder;
  final Duration delay;
  final Offset offset;
  final Duration duration;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: widget.duration);
  late final Animation<double> _curve =
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);

  ScrollController? _scroll;
  bool _triggered = false;
  Timer? _delayTimer;
  Timer? _pollTimer;
  int _polls = 0;
  double _viewport = 0;

  @override
  void initState() {
    super.initState();
    // Safety net: keep checking for a few seconds after mount, so content
    // already on screen always appears even if no scroll event happens.
    _pollTimer = Timer.periodic(const Duration(milliseconds: 250), (t) {
      _polls++;
      _check();
      if (_triggered || _polls > 16) t.cancel();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scroll = RevealScope.maybeOf(context);
    if (scroll != _scroll) {
      _scroll?.removeListener(_check);
      _scroll = scroll;
      _scroll?.addListener(_check);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  double get _viewportHeight {
    if (_viewport > 0) return _viewport;
    final view = WidgetsBinding.instance.platformDispatcher.views.first;
    final h = view.physicalSize.height / view.devicePixelRatio;
    return h > 0 ? h : 800;
  }

  void _check() {
    if (_triggered || !mounted) return;
    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox ||
        !renderObject.attached ||
        !renderObject.hasSize) {
      return;
    }
    final top = renderObject.localToGlobal(Offset.zero).dy;
    if (top < _viewportHeight * 0.92) {
      _triggered = true;
      _pollTimer?.cancel();
      _scroll?.removeListener(_check);
      _delayTimer = Timer(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _pollTimer?.cancel();
    _scroll?.removeListener(_check);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _viewport = MediaQuery.sizeOf(context).height;
    return AnimatedBuilder(
      animation: _curve,
      child: widget.child,
      builder: (context, child) {
        final t = _curve.value;
        final content =
            widget.builder != null ? widget.builder!(context, t) : child!;
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: widget.offset * (1 - t),
            child: content,
          ),
        );
      },
    );
  }
}
