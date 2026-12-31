import 'package:flutter/material.dart';
import '../../../core/voice_service.dart';

class ToddlerDraggableObject<T extends Object> extends StatelessWidget {
  final T data;
  final Widget child;
  final VoidCallback? onTap;
  final bool selected;
  final bool matched;
  final Color borderColor;

  const ToddlerDraggableObject({
    super.key,
    required this.data,
    required this.child,
    this.onTap,
    this.selected = false,
    this.matched = false,
    this.borderColor = const Color(0xFFCBD5E1),
  });

  @override
  Widget build(BuildContext context) {
    if (matched) {
      return Opacity(opacity: 0.25, child: _card(false));
    }

    return Draggable<T>(
      data: data,
      feedback: Material(
        color: Colors.transparent,
        child: Transform.scale(scale: 1.08, child: _card(true)),
      ),
      childWhenDragging: Opacity(opacity: 0.35, child: _card(false)),
      onDragStarted: () => VoiceService.playSfx(MiloSfx.tap),
      child: GestureDetector(
        onTap: () {
          VoiceService.playSfx(MiloSfx.tap);
          onTap?.call();
        },
        child: _card(false),
      ),
    );
  }

  Widget _card(bool elevated) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: selected ? const Color(0xFFEEF2FF) : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: selected ? const Color(0xFF4F46E5) : borderColor,
          width: selected ? 3 : 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: elevated ? 0.18 : 0.06),
            blurRadius: elevated ? 16 : 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
