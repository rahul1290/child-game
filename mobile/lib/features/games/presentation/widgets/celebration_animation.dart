import 'dart:math' as math;
import 'package:flutter/material.dart';

class CelebrationAnimation extends StatefulWidget {
  final bool active;
  const CelebrationAnimation({super.key, required this.active});

  @override
  State<CelebrationAnimation> createState() => _CelebrationAnimationState();
}

class _CelebrationAnimationState extends State<CelebrationAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    if (widget.active) _controller.forward();
  }

  @override
  void didUpdateWidget(covariant CelebrationAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) return const SizedBox.shrink();

    return IgnorePointer(
      child: SizedBox(
        height: 46,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = _controller.value;
            final opacity = (1.0 - t * 0.4).clamp(0.0, 1.0);
            return Opacity(
              opacity: opacity,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(5, (i) {
                  final offset = math.sin((t * math.pi) + i) * 10;
                  final icons = ['⭐', '✨', '🎉', '🌟', '⭐'];
                  return Transform.translate(
                    offset: Offset(0, -offset.abs()),
                    child: Transform.scale(
                      scale: 0.8 + (0.4 * math.sin(t * math.pi)),
                      child: Text(icons[i], style: const TextStyle(fontSize: 26)),
                    ),
                  );
                }),
              ),
            );
          },
        ),
      ),
    );
  }
}
