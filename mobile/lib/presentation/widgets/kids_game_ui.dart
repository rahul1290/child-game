import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/voice_service.dart';

/// Outlined cartoon headline text for kid-friendly game headers.
class CartoonOutlinedText extends StatelessWidget {
  final String text;
  final double fontSize;
  final Color fillColor;
  final Color strokeColor;
  final double strokeWidth;

  const CartoonOutlinedText(
    this.text, {
    super.key,
    this.fontSize = 24,
    this.fillColor = Colors.white,
    this.strokeColor = const Color(0xFF4C1D95),
    this.strokeWidth = 5,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            height: 1.1,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = strokeWidth
              ..strokeJoin = StrokeJoin.round
              ..color = strokeColor,
          ),
        ),
        Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            height: 1.1,
            color: fillColor,
            shadows: [
              Shadow(
                color: strokeColor.withValues(alpha: 0.35),
                offset: const Offset(0, 3),
                blurRadius: 4,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Glossy 3D beveled button with top shine and bounce-on-tap feel.
class Glossy3DButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final List<Color> gradientColors;
  final Color bevelColor;
  final double borderRadius;
  final EdgeInsetsGeometry padding;

  const Glossy3DButton({
    super.key,
    required this.child,
    required this.onTap,
    required this.gradientColors,
    required this.bevelColor,
    this.borderRadius = 28,
    this.padding = const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
  });

  @override
  State<Glossy3DButton> createState() => _Glossy3DButtonState();
}

class _Glossy3DButtonState extends State<Glossy3DButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) {
        setState(() => _pressed = false);
        VoiceService.playSfx(MiloSfx.tap);
        widget.onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        transform: Matrix4.translationValues(0, _pressed ? 4 : 0, 0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          color: widget.bevelColor,
          boxShadow: [
            if (!_pressed)
              BoxShadow(
                color: widget.bevelColor.withValues(alpha: 0.45),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
          ],
        ),
        padding: EdgeInsets.only(bottom: _pressed ? 2 : 6),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: widget.gradientColors,
            ),
            border: Border.all(color: Colors.white.withValues(alpha: 0.65), width: 2),
          ),
          child: Stack(
            children: [
              // Top glossy reflection bar
              Positioned(
                top: 4,
                left: 16,
                right: 16,
                height: 10,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.55),
                        Colors.white.withValues(alpha: 0.08),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(padding: widget.padding, child: widget.child),
            ],
          ),
        ),
      ),
    );
  }
}

/// Wooden explorer banner with leaf accents, class picker pill, stars & XP.
class WoodenStatsBanner extends StatelessWidget {
  final String studentName;
  final String classLabel;
  final int stars;
  final int xp;
  final VoidCallback onSelectClass;

  const WoodenStatsBanner({
    super.key,
    required this.studentName,
    required this.classLabel,
    required this.stars,
    required this.xp,
    required this.onSelectClass,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFA46B39), Color(0xFF7C4A21)],
            ),
            border: Border.all(color: const Color(0xFF5C3415), width: 2.5),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF5C3415).withValues(alpha: 0.35),
                blurRadius: 8,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              // Compass Icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFE0F2FE),
                  border: Border.all(color: Colors.white, width: 2.5),
                ),
                child: const Center(child: Text('🧭', style: TextStyle(fontSize: 22))),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF5B21B6),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFC4B5FD), width: 1.5),
                      ),
                      child: Text(
                        studentName,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    InkWell(
                      onTap: onSelectClass,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$classLabel ▾',
                          style: const TextStyle(
                            color: Color(0xFF334155),
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Stars & XP
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Text('⭐', style: TextStyle(fontSize: 20)),
                    const SizedBox(width: 4),
                    Text(
                      '$stars',
                      style: const TextStyle(
                        color: Color(0xFFFDE047),
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(width: 1.5, height: 20, color: Colors.white24),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF9333EA),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE9D5FF), width: 1.2),
                      ),
                      child: const Text(
                        'XP',
                        style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '$xp',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Corner leaves
        const Positioned(top: -10, left: -4, child: Text('🌿', style: TextStyle(fontSize: 22))),
        const Positioned(top: -10, right: -4, child: Text('🌱', style: TextStyle(fontSize: 22))),
      ],
    );
  }
}

/// Glossy pastel game card tile (like Pick a Subject, My Rewards, My Progress, Class).
class GlossyTileCard extends StatelessWidget {
  final String emoji;
  final String title;
  final List<Color> gradientColors;
  final Color bevelColor;
  final VoidCallback onTap;
  final bool showBadge;

  const GlossyTileCard({
    super.key,
    required this.emoji,
    required this.title,
    required this.gradientColors,
    required this.bevelColor,
    required this.onTap,
    this.showBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Glossy3DButton(
          onTap: onTap,
          gradientColors: gradientColors,
          bevelColor: bevelColor,
          borderRadius: 24,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 40)),
                const SizedBox(height: 6),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF0F172A),
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (showBadge)
          Positioned(
            top: -4,
            right: -4,
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
      ],
    );
  }
}

/// Scenic meadow footer with animated bouncing bunny & squirrel + flowers.
class MeadowCrittersFooter extends StatefulWidget {
  const MeadowCrittersFooter({super.key});

  @override
  State<MeadowCrittersFooter> createState() => _MeadowCrittersFooterState();
}

class _MeadowCrittersFooterState extends State<MeadowCrittersFooter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 82,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final dy1 = math.sin(_controller.value * 2 * math.pi) * 4;
          final dy2 = math.cos(_controller.value * 2 * math.pi) * 4;
          return Stack(
            alignment: Alignment.bottomCenter,
            children: [
              // Rolling green grass strip
              Container(
                height: 44,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF84CC16), Color(0xFF4D7C0F)],
                  ),
                  borderRadius: BorderRadius.vertical(top: Radius.elliptical(220, 28)),
                ),
              ),
              Positioned(
                bottom: 8,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: const [
                    Text('🌸', style: TextStyle(fontSize: 18)),
                    Text('🌼', style: TextStyle(fontSize: 16)),
                    Text('🌷', style: TextStyle(fontSize: 18)),
                    Text('🌼', style: TextStyle(fontSize: 16)),
                  ],
                ),
              ),
              Positioned(
                left: 14,
                bottom: 10 + dy1.abs(),
                child: const Text('🐿️', style: TextStyle(fontSize: 44)),
              ),
              Positioned(
                right: 14,
                bottom: 10 + dy2.abs(),
                child: const Text('🐰', style: TextStyle(fontSize: 44)),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Animated sky clouds & hills painter for scenic kid-friendly header.
class SkyMeadowPainter extends CustomPainter {
  final double cloudPhase;

  const SkyMeadowPainter({required this.cloudPhase});

  @override
  void paint(Canvas canvas, Size size) {
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF38BDF8), Color(0xFFBAE6FD)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), skyPaint);

    // Sun glow
    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * 0.22),
      34,
      Paint()..color = const Color(0xFFFDE047).withValues(alpha: 0.45),
    );
    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * 0.22),
      20,
      Paint()..color = const Color(0xFFFEF08A),
    );

    // Drifting clouds
    final cloudPaint = Paint()..color = Colors.white.withValues(alpha: 0.88);
    void drawCloud(double baseX, double y, double scale) {
      final x = (baseX + cloudPhase * size.width) % (size.width + 120) - 60;
      canvas.drawCircle(Offset(x, y), 16 * scale, cloudPaint);
      canvas.drawCircle(Offset(x + 16 * scale, y - 5 * scale), 20 * scale, cloudPaint);
      canvas.drawCircle(Offset(x + 34 * scale, y), 15 * scale, cloudPaint);
    }

    drawCloud(40, size.height * 0.24, 1.0);
    drawCloud(size.width * 0.55, size.height * 0.16, 0.85);

    // Back green hill
    final backHill = Path()
      ..moveTo(0, size.height * 0.72)
      ..quadraticBezierTo(size.width * 0.35, size.height * 0.56, size.width * 0.7, size.height * 0.68)
      ..quadraticBezierTo(size.width * 0.88, size.height * 0.74, size.width, size.height * 0.64)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(backHill, Paint()..color = const Color(0xFF86EFAC));

    // Front lush hill
    final frontHill = Path()
      ..moveTo(0, size.height * 0.80)
      ..quadraticBezierTo(size.width * 0.45, size.height * 0.68, size.width, size.height * 0.78)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(frontHill, Paint()..color = const Color(0xFF4ADE80));
  }

  @override
  bool shouldRepaint(covariant SkyMeadowPainter oldDelegate) =>
      oldDelegate.cloudPhase != cloudPhase;
}
