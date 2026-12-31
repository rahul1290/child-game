import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Clean, flat toddler-friendly vector illustrations for fruits, animals,
/// shapes, and nature objects matching the pastel adventure theme.
class ToddlerVectorArt extends StatelessWidget {
  final String? assetKey;
  final String label;
  final double size;

  const ToddlerVectorArt({
    super.key,
    this.assetKey,
    required this.label,
    this.size = 76,
  });

  static String? resolveArtId(String? assetKey, String label) {
    final raw = '${assetKey ?? ''} $label'.toLowerCase();
    const map = <String, String>{
      'apple': 'apple',
      'red_apple': 'apple',
      'सेब': 'apple',
      'pomegranate': 'apple',
      'अनार': 'apple',
      'mango': 'mango',
      'आम': 'mango',
      'cat': 'cat',
      'बिल्ली': 'cat',
      'bat': 'bat',
      'चमगादड़': 'bat',
      'sun': 'sun',
      'सूरज': 'sun',
      'सूर्य': 'sun',
      'banana': 'banana',
      'केला': 'banana',
      'star': 'star',
      'तारा': 'star',
      'moon': 'moon',
      'चाँद': 'moon',
      'circle': 'circle',
      'वृत्त': 'circle',
      'triangle': 'triangle',
      'त्रिभुज': 'triangle',
      'square': 'square',
      'वर्ग': 'square',
      'elephant': 'elephant',
      'हाथी': 'elephant',
      'lion': 'lion',
      'शेर': 'lion',
      'rabbit': 'rabbit',
      'खरगोश': 'rabbit',
      'grapes': 'grapes',
      'अंगूर': 'grapes',
    };
    for (final entry in map.entries) {
      if (raw.contains(entry.key)) return entry.value;
    }
    return null;
  }

  static String? fallbackEmoji(String? assetKey, String label) {
    final raw = '${assetKey ?? ''} $label'.toLowerCase();
    const lookup = <String, String>{
      'cow': '🐄',
      'गाय': '🐄',
      'deer': '🦌',
      'हिरण': '🦌',
      'peacock': '🦚',
      'मोर': '🦚',
      'sparrow': '🐦',
      'eagle': '🦅',
      'crow': '🐦‍⬛',
      'candy': '🍬',
      'टॉफी': '🍬',
      'earth': '🌍',
      'पृथ्वी': '🌍',
      'mars': '🔴',
      'mercury': '🪐',
      'venus': '🌕',
      'root': '🌱',
      'जड़': '🌱',
      'leaf': '🍃',
      'पत्ती': '🍃',
      'water': '💧',
      'पानी': '💧',
      'oxygen': '🌬️',
      'bird': '🐦',
      'चूहा': '🐭',
      'mouse': '🐭',
      'rat': '🐭',
      'dog': '🐶',
      'कुत्ता': '🐶',
      'fish': '🐟',
      'मछली': '🐟',
      'duck': '🦆',
      'बत्तख': '🦆',
      'flower': '🌸',
      'फूल': '🌸',
      'tree': '🌳',
      'पेड़': '🌳',
    };
    for (final entry in lookup.entries) {
      if (raw.contains(entry.key)) return entry.value;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final artId = resolveArtId(assetKey, label);
    if (artId != null) {
      return CustomPaint(
        size: Size(size, size),
        painter: _ToddlerArtPainter(artId),
      );
    }
    final emoji = fallbackEmoji(assetKey, label);
    if (emoji != null) {
      return SizedBox(
        width: size,
        height: size,
        child: Center(
          child: Text(emoji, style: TextStyle(fontSize: size * 0.72)),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}

class _ToddlerArtPainter extends CustomPainter {
  final String artId;
  const _ToddlerArtPainter(this.artId);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final cy = h * 0.5;

    switch (artId) {
      case 'apple':
        final applePaint = Paint()..color = const Color(0xFFDC2626);
        final path = Path()
          ..moveTo(cx, h * 0.28)
          ..cubicTo(cx + w * 0.14, h * 0.18, w * 0.88, h * 0.28, w * 0.82, h * 0.60)
          ..cubicTo(w * 0.78, h * 0.86, cx + w * 0.10, h * 0.90, cx, h * 0.82)
          ..cubicTo(cx - w * 0.10, h * 0.90, w * 0.22, h * 0.86, w * 0.18, h * 0.60)
          ..cubicTo(w * 0.12, h * 0.28, cx - w * 0.14, h * 0.18, cx, h * 0.28)
          ..close();
        canvas.drawPath(path, applePaint);
        // Stem
        canvas.drawLine(
          Offset(cx, h * 0.29),
          Offset(cx + w * 0.04, h * 0.12),
          Paint()
            ..color = const Color(0xFF78350F)
            ..strokeWidth = w * 0.06
            ..strokeCap = StrokeCap.round,
        );
        // Leaf
        final leaf = Path()
          ..moveTo(cx + w * 0.02, h * 0.20)
          ..quadraticBezierTo(w * 0.72, h * 0.08, w * 0.74, h * 0.23)
          ..quadraticBezierTo(w * 0.58, h * 0.29, cx + w * 0.02, h * 0.20);
        canvas.drawPath(leaf, Paint()..color = const Color(0xFF16A34A));
        break;

      case 'mango':
        canvas.save();
        canvas.translate(cx, cy + h * 0.04);
        canvas.rotate(0.28);
        final mango = Path()
          ..moveTo(0, -h * 0.34)
          ..cubicTo(w * 0.30, -h * 0.30, w * 0.30, h * 0.26, -w * 0.06, h * 0.36)
          ..cubicTo(-w * 0.28, h * 0.32, -w * 0.28, -h * 0.26, 0, -h * 0.34)
          ..close();
        canvas.drawPath(mango, Paint()..color = const Color(0xFFFBBF24));
        canvas.drawLine(
          Offset(0, -h * 0.33),
          Offset(w * 0.04, -h * 0.44),
          Paint()
            ..color = const Color(0xFF78350F)
            ..strokeWidth = w * 0.055
            ..strokeCap = StrokeCap.round,
        );
        canvas.restore();
        break;

      case 'cat':
        final orange = Paint()..color = const Color(0xFFEA8324);
        final head = Path()
          ..moveTo(w * 0.20, h * 0.14)
          ..lineTo(w * 0.37, h * 0.32)
          ..lineTo(w * 0.63, h * 0.32)
          ..lineTo(w * 0.80, h * 0.14)
          ..lineTo(w * 0.82, h * 0.56)
          ..cubicTo(w * 0.82, h * 0.84, w * 0.18, h * 0.84, w * 0.18, h * 0.56)
          ..close();
        canvas.drawPath(head, orange);
        final eye = Paint()..color = const Color(0xFF0F172A);
        canvas.drawCircle(Offset(w * 0.38, h * 0.50), w * 0.055, eye);
        canvas.drawCircle(Offset(w * 0.62, h * 0.50), w * 0.055, eye);
        final nose = Path()
          ..moveTo(cx - w * 0.05, h * 0.60)
          ..lineTo(cx + w * 0.05, h * 0.60)
          ..lineTo(cx, h * 0.67)
          ..close();
        canvas.drawPath(nose, Paint()..color = const Color(0xFF9A3412));
        final whisker = Paint()
          ..color = const Color(0xFF0F172A)
          ..strokeWidth = w * 0.03
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(w * 0.10, h * 0.57), Offset(w * 0.28, h * 0.60), whisker);
        canvas.drawLine(Offset(w * 0.09, h * 0.68), Offset(w * 0.28, h * 0.66), whisker);
        canvas.drawLine(Offset(w * 0.90, h * 0.57), Offset(w * 0.72, h * 0.60), whisker);
        canvas.drawLine(Offset(w * 0.91, h * 0.68), Offset(w * 0.72, h * 0.66), whisker);
        break;

      case 'bat':
        final batPaint = Paint()..color = const Color(0xFF6D4AFF);
        final wings = Path()
          ..moveTo(cx, h * 0.35)
          ..lineTo(w * 0.43, h * 0.27)
          ..lineTo(w * 0.46, h * 0.36)
          ..lineTo(w * 0.54, h * 0.36)
          ..lineTo(w * 0.57, h * 0.27)
          ..lineTo(cx, h * 0.35)
          ..moveTo(w * 0.08, h * 0.38)
          ..quadraticBezierTo(w * 0.28, h * 0.28, w * 0.44, h * 0.42)
          ..lineTo(w * 0.56, h * 0.42)
          ..quadraticBezierTo(w * 0.72, h * 0.28, w * 0.92, h * 0.38)
          ..quadraticBezierTo(w * 0.85, h * 0.66, w * 0.72, h * 0.62)
          ..quadraticBezierTo(w * 0.62, h * 0.68, w * 0.56, h * 0.62)
          ..lineTo(cx, h * 0.72)
          ..lineTo(w * 0.44, h * 0.62)
          ..quadraticBezierTo(w * 0.38, h * 0.68, w * 0.28, h * 0.62)
          ..quadraticBezierTo(w * 0.15, h * 0.66, w * 0.08, h * 0.38)
          ..close();
        canvas.drawPath(wings, batPaint);
        final white = Paint()..color = Colors.white;
        canvas.drawCircle(Offset(w * 0.44, h * 0.48), w * 0.032, white);
        canvas.drawCircle(Offset(w * 0.56, h * 0.48), w * 0.032, white);
        break;

      case 'sun':
        final sunPaint = Paint()..color = const Color(0xFFF59E0B);
        canvas.drawCircle(Offset(cx, cy), w * 0.23, sunPaint);
        final rayPaint = Paint()
          ..color = const Color(0xFFF59E0B)
          ..strokeWidth = w * 0.065
          ..strokeCap = StrokeCap.round;
        for (int i = 0; i < 8; i++) {
          final a = i * math.pi / 4;
          canvas.drawLine(
            Offset(cx + math.cos(a) * w * 0.31, cy + math.sin(a) * h * 0.31),
            Offset(cx + math.cos(a) * w * 0.42, cy + math.sin(a) * h * 0.42),
            rayPaint,
          );
        }
        break;

      case 'star':
        final path = Path();
        for (int i = 0; i < 10; i++) {
          final r = i.isEven ? w * 0.40 : w * 0.18;
          final a = -math.pi / 2 + i * math.pi / 5;
          final px = cx + math.cos(a) * r;
          final py = cy + math.sin(a) * r;
          if (i == 0) {
            path.moveTo(px, py);
          } else {
            path.lineTo(px, py);
          }
        }
        path.close();
        canvas.drawPath(path, Paint()..color = const Color(0xFFFBBF24));
        break;

      case 'moon':
        canvas.drawCircle(Offset(cx, cy), w * 0.34, Paint()..color = const Color(0xFFFACC15));
        canvas.drawCircle(Offset(cx + w * 0.14, cy - h * 0.08), w * 0.28, Paint()..color = Colors.white);
        break;

      case 'circle':
        canvas.drawCircle(Offset(cx, cy), w * 0.35, Paint()..color = const Color(0xFF3B82F6));
        break;

      case 'triangle':
        final tri = Path()
          ..moveTo(cx, h * 0.15)
          ..lineTo(w * 0.85, h * 0.82)
          ..lineTo(w * 0.15, h * 0.82)
          ..close();
        canvas.drawPath(tri, Paint()..color = const Color(0xFFEF4444));
        break;

      case 'square':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(cx, cy), width: w * 0.66, height: h * 0.66),
            Radius.circular(w * 0.10),
          ),
          Paint()..color = const Color(0xFF10B981),
        );
        break;

      case 'banana':
        final b = Path()
          ..moveTo(w * 0.22, h * 0.68)
          ..quadraticBezierTo(w * 0.54, h * 0.84, w * 0.82, h * 0.30)
          ..quadraticBezierTo(w * 0.58, h * 0.62, w * 0.22, h * 0.68);
        canvas.drawPath(
          b,
          Paint()
            ..color = const Color(0xFFFACC15)
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.15
            ..strokeCap = StrokeCap.round,
        );
        break;

      case 'grapes':
        final g = Paint()..color = const Color(0xFF8B5CF6);
        final pts = [
          Offset(cx - w * 0.14, h * 0.36),
          Offset(cx + w * 0.14, h * 0.36),
          Offset(cx - w * 0.22, h * 0.52),
          Offset(cx, h * 0.52),
          Offset(cx + w * 0.22, h * 0.52),
          Offset(cx - w * 0.11, h * 0.68),
          Offset(cx + w * 0.11, h * 0.68),
          Offset(cx, h * 0.82),
        ];
        for (final p in pts) {
          canvas.drawCircle(p, w * 0.11, g);
        }
        canvas.drawLine(
          Offset(cx, h * 0.25),
          Offset(cx, h * 0.12),
          Paint()
            ..color = const Color(0xFF16A34A)
            ..strokeWidth = w * 0.055
            ..strokeCap = StrokeCap.round,
        );
        break;

      default:
        // Friendly animal emoji fallback inside painter is not needed;
        // animal vector art for elephant, lion, rabbit
        final emoji = artId == 'elephant'
            ? '🐘'
            : artId == 'lion'
                ? '🦁'
                : '🐰';
        final tp = TextPainter(
          text: TextSpan(text: emoji, style: TextStyle(fontSize: w * 0.72)),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(cx - tp.width / 2, cy - tp.height / 2));
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _ToddlerArtPainter oldDelegate) => oldDelegate.artId != artId;
}
