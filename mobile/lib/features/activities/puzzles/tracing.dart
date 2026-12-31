import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/voice_service.dart';
import '../engine/activity_renderer.dart';
import '../models/toddler_activity_models.dart';
import '../widgets/activity_canvas.dart';

class TracingActivity extends StatefulWidget implements ActivityRendererContract {
  @override
  final ToddlerActivityModel activity;
  @override
  final String languageCode;
  @override
  final OnActivityCompleted onResult;

  const TracingActivity({
    super.key,
    required this.activity,
    required this.languageCode,
    required this.onResult,
  });

  @override
  State<TracingActivity> createState() => _TracingActivityState();
}

class _TracingActivityState extends State<TracingActivity> {
  final List<Offset?> _points = [];
  bool _completed = false;

  String get _shape => (widget.activity.configJson['shape'] as String?) ?? 'circle';

  Color get _strokeColor {
    final clean = ((widget.activity.configJson['stroke_color'] as String?) ?? '#4F46E5')
        .replaceFirst('#', '');
    return clean.length == 6 ? Color(int.parse('FF$clean', radix: 16)) : const Color(0xFF4F46E5);
  }

  void _checkCompletion() {
    if (_completed) return;
    final drawnCount = _points.whereType<Offset>().length;
    if (drawnCount >= 24) {
      setState(() => _completed = true);
      widget.onResult(ActivityEvaluationResult(
        isComplete: true,
        savedState: {'shape': _shape, 'points': drawnCount},
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isHi = widget.languageCode == 'hi';
    return ActivityCanvas(
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final side = math.min(constraints.maxWidth, 270.0);
              return GestureDetector(
                onPanStart: (details) {
                  VoiceService.playSfx(MiloSfx.tap);
                  setState(() => _points.add(details.localPosition));
                },
                onPanUpdate: (details) {
                  setState(() => _points.add(details.localPosition));
                  _checkCompletion();
                },
                onPanEnd: (_) => setState(() => _points.add(null)),
                child: Container(
                  width: side,
                  height: side,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: _completed ? const Color(0xFF15803D) : const Color(0xFFCBD5E1),
                      width: 2.5,
                    ),
                  ),
                  child: CustomPaint(
                    size: Size(side, side),
                    painter: _TracingPainter(
                      shape: _shape,
                      points: List<Offset?>.from(_points),
                      strokeColor: _strokeColor,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: () => setState(() {
                  _points.clear();
                  _completed = false;
                }),
                icon: const Icon(Icons.refresh_rounded),
                label: Text(isHi ? 'साफ करें' : 'Clear'),
              ),
              const Spacer(),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _completed ? const Color(0xFF15803D) : const Color(0xFF4F46E5),
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  if (_points.whereType<Offset>().length >= 8) {
                    setState(() => _completed = true);
                    widget.onResult(ActivityEvaluationResult(isComplete: true, savedState: {'shape': _shape}));
                  } else {
                    widget.onResult(const ActivityEvaluationResult(
                      isComplete: false,
                      isGentleRetry: true,
                      feedbackEn: 'Slide your finger along the dotted shape!',
                      feedbackHi: 'बिंदुओं वाली रेखा पर अपनी उँगली चलाएँ!',
                    ));
                  }
                },
                icon: const Icon(Icons.check_circle_rounded),
                label: Text(isHi ? 'हो गया!' : 'Done Tracing!'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TracingPainter extends CustomPainter {
  final String shape;
  final List<Offset?> points;
  final Color strokeColor;

  const _TracingPainter({
    required this.shape,
    required this.points,
    required this.strokeColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final guidePaint = Paint()
      ..color = const Color(0xFF94A3B8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;

    // Guide dots around shape
    if (shape == 'triangle') {
      final p1 = Offset(cx, size.height * 0.16);
      final p2 = Offset(size.width * 0.84, size.height * 0.82);
      final p3 = Offset(size.width * 0.16, size.height * 0.82);
      canvas.drawLine(p1, p2, guidePaint..color = const Color(0xFFCBD5E1));
      canvas.drawLine(p2, p3, guidePaint);
      canvas.drawLine(p3, p1, guidePaint);
      for (final corner in [p1, p2, p3]) {
        canvas.drawCircle(corner, 9, Paint()..color = const Color(0xFFF59E0B));
      }
    } else {
      final r = size.width * 0.34;
      for (int i = 0; i < 20; i++) {
        final angle = (i / 20) * 2 * math.pi;
        final pt = Offset(cx + math.cos(angle) * r, cy + math.sin(angle) * r);
        canvas.drawCircle(pt, i == 0 ? 10 : 4.5, Paint()..color = i == 0 ? const Color(0xFFF59E0B) : const Color(0xFF94A3B8));
      }
    }

    // Kid's finger trail
    final userPaint = Paint()
      ..color = strokeColor
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 12;

    for (int i = 0; i < points.length - 1; i++) {
      final a = points[i];
      final b = points[i + 1];
      if (a != null && b != null) {
        canvas.drawLine(a, b, userPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TracingPainter oldDelegate) => true;
}
