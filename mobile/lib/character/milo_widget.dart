import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';
import '../core/voice_service.dart';
import 'milo_controller.dart';

class MiloCharacterWidget extends ConsumerStatefulWidget {
  final String languageCode;
  final double size;
  final bool showSpeechBubble;
  final bool bareAvatar;
  final VoidCallback? onTap;

  const MiloCharacterWidget({
    super.key,
    required this.languageCode,
    this.size = 76,
    this.showSpeechBubble = true,
    this.bareAvatar = false,
    this.onTap,
  });

  @override
  ConsumerState<MiloCharacterWidget> createState() => _MiloCharacterWidgetState();
}

class _MiloCharacterWidgetState extends ConsumerState<MiloCharacterWidget>
    with TickerProviderStateMixin {
  late final AnimationController _loopController;
  late final AnimationController _blinkController;
  late final AnimationController _talkController;

  @override
  void initState() {
    super.initState();
    _loopController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();

    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();

    _talkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _loopController.dispose();
    _blinkController.dispose();
    _talkController.dispose();
    super.dispose();
  }

  Color _badgeColor(MiloState s) {
    switch (s) {
      case MiloState.celebrating:
      case MiloState.happy:
        return const Color(0xFF10B981);
      case MiloState.encouraging:
        return const Color(0xFFF97316);
      case MiloState.thinking:
        return const Color(0xFFF59E0B);
      case MiloState.wave:
      case MiloState.talking:
      case MiloState.idle:
        return const Color(0xFF4F46E5);
    }
  }

  String _lottieAssetForState(MiloState s) {
    if (s == MiloState.celebrating || s == MiloState.happy) {
      return 'assets/animations/milo_celebrating.json';
    }
    return 'assets/animations/milo_idle.json';
  }

  @override
  Widget build(BuildContext context) {
    final milo = ref.watch(miloControllerProvider);
    final accent = _badgeColor(milo.animationState);
    final size = widget.size;

    void handleTap() {
      if (widget.onTap != null) {
        widget.onTap!();
        return;
      }
      VoiceService.playSfx(MiloSfx.wave);
      VoiceService.speak(milo.messageFor(widget.languageCode), widget.languageCode);
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: handleTap,
      child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        AnimatedBuilder(
          animation: Listenable.merge([_loopController, _blinkController, _talkController]),
          builder: (context, _) {
            final t = _loopController.value;
            final wavePhase = math.sin(t * 2 * math.pi);

            double bobY = wavePhase * 2.5;
            double tilt = 0;
            double scale = 1.0;

            switch (milo.animationState) {
              case MiloState.celebrating:
              case MiloState.happy:
                bobY = -math.sin(t * 2 * math.pi).abs() * 7.5;
                scale = 1.0 + 0.05 * math.sin(t * 4 * math.pi);
                tilt = 0.06 * math.sin(t * 2 * math.pi);
                break;
              case MiloState.wave:
                bobY = -math.sin(t * 2 * math.pi).abs() * 3.5;
                tilt = 0.05 * wavePhase;
                break;
              case MiloState.thinking:
                tilt = -0.10 + 0.03 * wavePhase;
                break;
              case MiloState.encouraging:
                bobY = wavePhase * 3.5;
                tilt = 0.04 * wavePhase;
                break;
              case MiloState.talking:
                bobY = math.sin(t * 4 * math.pi) * 2.0;
                break;
              case MiloState.idle:
                bobY = wavePhase * 2.0;
                break;
            }

            // Periodic natural eye blink near end of blink cycle
            final blinkProgress = _blinkController.value;
            final isBlinking = blinkProgress > 0.92 && blinkProgress < 0.98;
            final mouthOpen = (milo.animationState == MiloState.talking ||
                    milo.animationState == MiloState.celebrating ||
                    milo.animationState == MiloState.happy)
                ? _talkController.value
                : 0.15;

            return Transform.translate(
              offset: Offset(0, bobY),
              child: Transform.rotate(
                angle: tilt,
                child: Transform.scale(
                  scale: scale,
                  child: widget.bareAvatar
                      ? SizedBox(
                          width: size,
                          height: size,
                          child: Center(
                            child: CustomPaint(
                              size: Size(size * 0.92, size * 0.92),
                              painter: _MiloOwlPainter(
                                state: milo.animationState,
                                wingPhase: wavePhase,
                                isBlinking: isBlinking,
                                mouthOpen: mouthOpen,
                                sparklePhase: t,
                                accent: accent,
                              ),
                            ),
                          ),
                        )
                      : Container(
                          width: size,
                          height: size,
                          decoration: BoxDecoration(
                            gradient: RadialGradient(
                              colors: [
                                accent.withValues(alpha: 0.22),
                                accent.withValues(alpha: 0.07),
                              ],
                            ),
                            shape: BoxShape.circle,
                            border: Border.all(color: accent, width: 2.5),
                            boxShadow: [
                              BoxShadow(
                                color: accent.withValues(alpha: 0.22),
                                blurRadius: 10,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Opacity(
                                opacity: 0.25,
                                child: ClipOval(
                                  child: Lottie.asset(
                                    _lottieAssetForState(milo.animationState),
                                    width: size * 0.92,
                                    height: size * 0.92,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                                  ),
                                ),
                              ),
                              CustomPaint(
                                size: Size(size * 0.84, size * 0.84),
                                painter: _MiloOwlPainter(
                                  state: milo.animationState,
                                  wingPhase: wavePhase,
                                  isBlinking: isBlinking,
                                  mouthOpen: mouthOpen,
                                  sparklePhase: t,
                                  accent: accent,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
            );
          },
        ),
        if (widget.showSpeechBubble) ...[
          const SizedBox(width: 10),
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.96),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: accent.withValues(alpha: 0.45), width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0EA5E9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      widget.languageCode == 'hi' ? 'माइलो' : 'Milo',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    milo.messageFor(widget.languageCode),
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
      ),
    );
  }
}

class _MiloOwlPainter extends CustomPainter {
  final MiloState state;
  final double wingPhase;
  final bool isBlinking;
  final double mouthOpen;
  final double sparklePhase;
  final Color accent;

  _MiloOwlPainter({
    required this.state,
    required this.wingPhase,
    required this.isBlinking,
    required this.mouthOpen,
    required this.sparklePhase,
    required this.accent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2 + size.height * 0.04;
    final r = size.width * 0.34;

    final bodyPaint = Paint()..color = const Color(0xFF6366F1);
    final bellyPaint = Paint()..color = const Color(0xFFE0E7FF);
    final wingPaint = Paint()..color = const Color(0xFF4338CA);
    final eyeWhite = Paint()..color = Colors.white;
    final pupilPaint = Paint()..color = const Color(0xFF0F172A);
    final beakPaint = Paint()..color = const Color(0xFFF59E0B);

    // Ear tufts
    final leftTuft = Path()
      ..moveTo(cx - r * 0.72, cy - r * 0.55)
      ..lineTo(cx - r * 0.92, cy - r * 1.08)
      ..lineTo(cx - r * 0.32, cy - r * 0.85)
      ..close();
    final rightTuft = Path()
      ..moveTo(cx + r * 0.72, cy - r * 0.55)
      ..lineTo(cx + r * 0.92, cy - r * 1.08)
      ..lineTo(cx + r * 0.32, cy - r * 0.85)
      ..close();
    canvas.drawPath(leftTuft, wingPaint);
    canvas.drawPath(rightTuft, wingPaint);

    // Left & Right animated wings
    final leftAngle = (state == MiloState.celebrating || state == MiloState.happy)
        ? -0.8 + wingPhase * 0.45
        : (state == MiloState.encouraging ? -0.3 + wingPhase * 0.15 : wingPhase * 0.1);
    final rightAngle = (state == MiloState.wave)
        ? 0.95 + wingPhase * 0.55
        : (state == MiloState.celebrating || state == MiloState.happy)
            ? 0.8 - wingPhase * 0.45
            : -wingPhase * 0.1;

    canvas.save();
    canvas.translate(cx - r * 0.85, cy + r * 0.05);
    canvas.rotate(leftAngle);
    canvas.drawOval(Rect.fromCenter(center: Offset(-r * 0.15, r * 0.25), width: r * 0.52, height: r * 0.95), wingPaint);
    canvas.restore();

    canvas.save();
    canvas.translate(cx + r * 0.85, cy + r * 0.05);
    canvas.rotate(rightAngle);
    canvas.drawOval(Rect.fromCenter(center: Offset(r * 0.15, r * 0.25), width: r * 0.52, height: r * 0.95), wingPaint);
    canvas.restore();

    // Owl body
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy), width: r * 2.0, height: r * 2.15),
      bodyPaint,
    );

    // Belly
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy + r * 0.36), width: r * 1.25, height: r * 1.1),
      bellyPaint,
    );

    // Eyes
    final eyeY = cy - r * 0.28;
    final eyeOffset = r * 0.42;
    final eyeRadius = r * 0.35;

    canvas.drawCircle(Offset(cx - eyeOffset, eyeY), eyeRadius, eyeWhite);
    canvas.drawCircle(Offset(cx + eyeOffset, eyeY), eyeRadius, eyeWhite);

    if (isBlinking) {
      final blinkLine = Paint()
        ..color = const Color(0xFF1E293B)
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(cx - eyeOffset - eyeRadius * 0.5, eyeY),
        Offset(cx - eyeOffset + eyeRadius * 0.5, eyeY),
        blinkLine,
      );
      canvas.drawLine(
        Offset(cx + eyeOffset - eyeRadius * 0.5, eyeY),
        Offset(cx + eyeOffset + eyeRadius * 0.5, eyeY),
        blinkLine,
      );
    } else if (state == MiloState.happy || state == MiloState.celebrating) {
      final happyArc = Paint()
        ..color = const Color(0xFF0F172A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx - eyeOffset, eyeY + 2), radius: eyeRadius * 0.45),
        math.pi,
        math.pi,
        false,
        happyArc,
      );
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx + eyeOffset, eyeY + 2), radius: eyeRadius * 0.45),
        math.pi,
        math.pi,
        false,
        happyArc,
      );
    } else {
      final lookOffsetX = state == MiloState.thinking ? wingPhase * 2.5 : 0.0;
      final lookOffsetY = state == MiloState.thinking ? -2.5 : 0.0;
      canvas.drawCircle(Offset(cx - eyeOffset + lookOffsetX, eyeY + lookOffsetY), eyeRadius * 0.46, pupilPaint);
      canvas.drawCircle(Offset(cx + eyeOffset + lookOffsetX, eyeY + lookOffsetY), eyeRadius * 0.46, pupilPaint);
      canvas.drawCircle(Offset(cx - eyeOffset + lookOffsetX - 2, eyeY + lookOffsetY - 2), eyeRadius * 0.16, eyeWhite);
      canvas.drawCircle(Offset(cx + eyeOffset + lookOffsetX - 2, eyeY + lookOffsetY - 2), eyeRadius * 0.16, eyeWhite);
    }

    // Animated Beak
    final beakTopY = cy - r * 0.08;
    final upperBeak = Path()
      ..moveTo(cx - r * 0.18, beakTopY)
      ..lineTo(cx + r * 0.18, beakTopY)
      ..lineTo(cx, beakTopY + r * 0.24)
      ..close();
    canvas.drawPath(upperBeak, beakPaint);

    if (mouthOpen > 0.3) {
      final mouthHeight = r * (0.1 + 0.16 * mouthOpen);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, beakTopY + r * 0.22), width: r * 0.22, height: mouthHeight),
        Paint()..color = const Color(0xFFDC2626),
      );
    }

    // Celebration sparkles
    if (state == MiloState.celebrating || state == MiloState.happy) {
      final starPaint = Paint()..color = const Color(0xFFFBBF24);
      for (int i = 0; i < 4; i++) {
        final angle = (sparklePhase * 2 * math.pi) + (i * math.pi / 2);
        final sx = cx + math.cos(angle) * (r * 1.35);
        final sy = cy + math.sin(angle) * (r * 1.35);
        canvas.drawCircle(Offset(sx, sy), 3.2, starPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MiloOwlPainter oldDelegate) => true;
}
