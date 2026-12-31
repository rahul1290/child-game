import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../character/milo_controller.dart';
import '../../../character/milo_widget.dart';
import '../../../core/voice_service.dart';

/// Animated Milo companion bar tailored for toddler activities.
class ActivityCharacterWidget extends ConsumerWidget {
  final String languageCode;
  final String message;
  final VoidCallback? onTap;

  const ActivityCharacterWidget({
    super.key,
    required this.languageCode,
    required this.message,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(miloControllerProvider);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (onTap != null) {
          onTap!();
          return;
        }
        VoiceService.playSfx(MiloSfx.wave);
        VoiceService.speak(message, languageCode);
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          MiloCharacterWidget(
            languageCode: languageCode,
            size: 62,
            showSpeechBubble: false,
            bareAvatar: true,
            onTap: () {
              VoiceService.playSfx(MiloSfx.wave);
              VoiceService.speak(message, languageCode);
            },
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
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
                message,
                style: const TextStyle(
                  fontSize: 14.5,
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
