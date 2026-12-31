import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/voice_service.dart';
import '../engine/activity_renderer.dart';
import '../models/toddler_activity_models.dart';
import '../widgets/activity_canvas.dart';
import '../widgets/draggable_object.dart';
import '../widgets/drop_target.dart';

class ShapeMatchingActivity extends StatefulWidget implements ActivityRendererContract {
  @override
  final ToddlerActivityModel activity;
  @override
  final String languageCode;
  @override
  final OnActivityCompleted onResult;

  const ShapeMatchingActivity({
    super.key,
    required this.activity,
    required this.languageCode,
    required this.onResult,
  });

  @override
  State<ShapeMatchingActivity> createState() => _ShapeMatchingActivityState();
}

class _ShapeMatchingActivityState extends State<ShapeMatchingActivity> {
  late final List<String> _shapes;
  late final List<String> _shuffled;
  final Set<String> _matched = {};
  String? _selected;

  static const _colors = <String, Color>{
    'circle': Color(0xFF3B82F6),
    'square': Color(0xFF22C55E),
    'triangle': Color(0xFFEF4444),
    'star': Color(0xFFFACC15),
    'heart': Color(0xFFEC4899),
    'oval': Color(0xFFA855F7),
    'rectangle': Color(0xFFF97316),
  };

  static const _labelsEn = <String, String>{
    'circle': 'Circle',
    'square': 'Square',
    'triangle': 'Triangle',
    'star': 'Star',
    'heart': 'Heart',
    'oval': 'Oval',
    'rectangle': 'Rectangle',
  };

  static const _labelsHi = <String, String>{
    'circle': 'गोला',
    'square': 'वर्ग',
    'triangle': 'त्रिभुज',
    'star': 'तारा',
    'heart': 'दिल',
    'oval': 'अंडाकार',
    'rectangle': 'आयत',
  };

  @override
  void initState() {
    super.initState();
    final raw = (widget.activity.configJson['shapes'] as List?) ??
        ['circle', 'square', 'triangle', 'star'];
    _shapes = raw.map((e) => e.toString()).toList();
    _shuffled = List<String>.from(_shapes)..shuffle();
  }

  void _tryMatch(String draggedShape, String targetShape) {
    if (draggedShape == targetShape) {
      VoiceService.playSfx(MiloSfx.correct);
      setState(() {
        _matched.add(targetShape);
        _selected = null;
      });
      if (_matched.length >= _shapes.length) {
        widget.onResult(ActivityEvaluationResult(
          isComplete: true,
          savedState: {'matched': _matched.toList()},
        ));
      }
    } else {
      setState(() => _selected = null);
      widget.onResult(const ActivityEvaluationResult(
        isComplete: false,
        isGentleRetry: true,
        feedbackEn: 'Look at the shape corners and try again!',
        feedbackHi: 'आकार के कोनों को देखकर फिर कोशिश करें!',
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isHi = widget.languageCode == 'hi';

    return ActivityCanvas(
      child: Column(
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: _shuffled.map((shape) {
              final color = _colors[shape] ?? const Color(0xFF4F46E5);
              final label = isHi ? (_labelsHi[shape] ?? shape) : (_labelsEn[shape] ?? shape);
              return SizedBox(
                width: 110,
                child: ToddlerDraggableObject<String>(
                  data: shape,
                  matched: _matched.contains(shape),
                  selected: _selected == shape,
                  borderColor: color.withValues(alpha: 0.7),
                  onTap: () => setState(() => _selected = shape),
                  child: Column(
                    children: [
                      CustomPaint(
                        size: const Size(52, 52),
                        painter: _ShapePainter(shape: shape, color: color, outlineOnly: false),
                      ),
                      const SizedBox(height: 6),
                      Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          const Divider(),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: _shapes.map((shape) {
              final color = _colors[shape] ?? const Color(0xFF4F46E5);
              final done = _matched.contains(shape);
              return SizedBox(
                width: 110,
                child: ToddlerDropTarget<String>(
                  accentColor: color,
                  isMatched: done,
                  onWillAccept: (_) => !done,
                  onAccept: (dragged) => _tryMatch(dragged, shape),
                  onTapFallback: _selected != null && !done ? () => _tryMatch(_selected!, shape) : null,
                  child: Column(
                    children: [
                      CustomPaint(
                        size: const Size(56, 56),
                        painter: _ShapePainter(shape: shape, color: color, outlineOnly: !done),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isHi ? (_labelsHi[shape] ?? shape) : (_labelsEn[shape] ?? shape),
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: color),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _ShapePainter extends CustomPainter {
  final String shape;
  final Color color;
  final bool outlineOnly;

  const _ShapePainter({
    required this.shape,
    required this.color,
    required this.outlineOnly,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;
    final paint = Paint()
      ..color = outlineOnly ? color.withValues(alpha: 0.45) : color
      ..style = outlineOnly ? PaintingStyle.stroke : PaintingStyle.fill
      ..strokeWidth = 3.5;

    switch (shape) {
      case 'circle':
        canvas.drawCircle(Offset(cx, cy), w * 0.40, paint);
        break;
      case 'square':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(cx, cy), width: w * 0.76, height: h * 0.76),
            const Radius.circular(8),
          ),
          paint,
        );
        break;
      case 'rectangle':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(cx, cy), width: w * 0.88, height: h * 0.56),
            const Radius.circular(8),
          ),
          paint,
        );
        break;
      case 'oval':
        canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy), width: w * 0.88, height: h * 0.58), paint);
        break;
      case 'triangle':
        final tri = Path()
          ..moveTo(cx, h * 0.12)
          ..lineTo(w * 0.88, h * 0.86)
          ..lineTo(w * 0.12, h * 0.86)
          ..close();
        canvas.drawPath(tri, paint);
        break;
      case 'heart':
        final heart = Path()
          ..moveTo(cx, h * 0.84)
          ..cubicTo(w * 0.10, h * 0.58, w * 0.08, h * 0.22, cx - w * 0.16, h * 0.20)
          ..cubicTo(cx - w * 0.04, h * 0.20, cx, h * 0.34, cx, h * 0.34)
          ..cubicTo(cx, h * 0.34, cx + w * 0.04, h * 0.20, cx + w * 0.16, h * 0.20)
          ..cubicTo(w * 0.92, h * 0.22, w * 0.90, h * 0.58, cx, h * 0.84)
          ..close();
        canvas.drawPath(heart, paint);
        break;
      case 'star':
      default:
        final path = Path();
        for (int i = 0; i < 10; i++) {
          final r = i.isEven ? w * 0.43 : w * 0.19;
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
        canvas.drawPath(path, paint);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _ShapePainter oldDelegate) =>
      oldDelegate.shape != shape || oldDelegate.outlineOnly != outlineOnly;
}
