import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../character/milo_controller.dart';
import '../../../../character/milo_widget.dart';

/// Clean bottom mascot row placing animated Milo on the left with a crisp
/// white rounded speech pill bubble (matches Image 2 bottom bar).
class CharacterWidget extends ConsumerWidget {
  final String languageCode;
  final double size;
  final VoidCallback? onSpeakTap;

  const CharacterWidget({
    super.key,
    required this.languageCode,
    this.size = 64,
    this.onSpeakTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final milo = ref.watch(miloControllerProvider);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onSpeakTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          MiloCharacterWidget(
            languageCode: languageCode,
            size: size,
            showSpeechBubble: false,
            bareAvatar: true,
            onTap: onSpeakTap,
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Text(
                milo.messageFor(languageCode),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
