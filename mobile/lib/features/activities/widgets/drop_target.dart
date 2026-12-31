import 'package:flutter/material.dart';

class ToddlerDropTarget<T extends Object> extends StatelessWidget {
  final bool Function(T data) onWillAccept;
  final void Function(T data) onAccept;
  final VoidCallback? onTapFallback;
  final Widget child;
  final Color accentColor;
  final bool isMatched;

  const ToddlerDropTarget({
    super.key,
    required this.onWillAccept,
    required this.onAccept,
    this.onTapFallback,
    required this.child,
    required this.accentColor,
    this.isMatched = false,
  });

  @override
  Widget build(BuildContext context) {
    return DragTarget<T>(
      onWillAcceptWithDetails: (details) => onWillAccept(details.data),
      onAcceptWithDetails: (details) => onAccept(details.data),
      builder: (context, candidateData, rejectedData) {
        final hovering = candidateData.isNotEmpty;
        return GestureDetector(
          onTap: onTapFallback,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isMatched
                  ? accentColor.withValues(alpha: 0.22)
                  : (hovering ? accentColor.withValues(alpha: 0.16) : Colors.white),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: isMatched
                    ? const Color(0xFF15803D)
                    : (hovering ? accentColor : accentColor.withValues(alpha: 0.65)),
                width: hovering || isMatched ? 3 : 2,
              ),
              boxShadow: [
                if (hovering || isMatched)
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
              ],
            ),
            child: child,
          ),
        );
      },
    );
  }
}
