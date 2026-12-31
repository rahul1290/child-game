import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/json_parsers.dart';
import '../../../core/voice_service.dart';
import '../engine/activity_renderer.dart';
import '../models/toddler_activity_models.dart';
import '../widgets/activity_canvas.dart';

class _VectorRegion {
  final String id;
  final Path path;
  const _VectorRegion(this.id, this.path);
}

class ColorFillingActivity extends StatefulWidget implements ActivityRendererContract {
  @override
  final ToddlerActivityModel activity;
  @override
  final String languageCode;
  @override
  final OnActivityCompleted onResult;

  const ColorFillingActivity({
    super.key,
    required this.activity,
    required this.languageCode,
    required this.onResult,
  });

  @override
  State<ColorFillingActivity> createState() => _ColorFillingActivityState();
}

class _ColorFillingActivityState extends State<ColorFillingActivity> {
  final Map<String, Color> _regionColors = {};
  final List<({String regionId, Color? prevColor})> _history = [];
  late Color _selectedColor;
  late List<Color> _palette;
  bool _completed = false;

  static const _defaultPalette = [
    Color(0xFFDC2626), // Hero Crimson Red
    Color(0xFFFACC15), // Hero Gold / Yellow
    Color(0xFF3B82F6), // Sky Blue
    Color(0xFF22C55E), // Emerald Green
    Color(0xFFFB923C), // Warm Orange
    Color(0xFFEC4899), // Bright Pink
    Color(0xFF8B5CF6), // Purple
  ];

  @override
  void initState() {
    super.initState();
    final raw = (widget.activity.configJson['palette'] as List?) ?? [];
    if (raw.isNotEmpty) {
      _palette = raw.map((hex) {
        final clean = hex.toString().replaceFirst('#', '');
        return clean.length == 6 ? Color(int.parse('FF$clean', radix: 16)) : const Color(0xFFEC4899);
      }).toList();
    } else {
      _palette = _defaultPalette;
    }
    _selectedColor = _palette.first;
  }

  String get _templateKey =>
      (widget.activity.configJson['template_key'] as String?) ?? 'butterfly';

  int get _minRegions =>
      parseJsonNullableInt(widget.activity.configJson['min_regions_to_complete']) ?? 4;

  Path _starPath(Offset c, double outerR, double innerR) {
    final p = Path();
    for (int i = 0; i < 10; i++) {
      final r = i.isEven ? outerR : innerR;
      final a = -math.pi / 2 + i * math.pi / 5;
      final pt = Offset(c.dx + math.cos(a) * r, c.dy + math.sin(a) * r);
      if (i == 0) {
        p.moveTo(pt.dx, pt.dy);
      } else {
        p.lineTo(pt.dx, pt.dy);
      }
    }
    return p..close();
  }

  List<_VectorRegion> _buildRegions(Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final cy = h * 0.5;

    switch (_templateKey) {
      case 'iron_hero':
      case 'svg_iron_hero':
        return [
          _VectorRegion(
            'left_arm',
            Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.16, h * 0.39, w * 0.14, h * 0.30), const Radius.circular(14))),
          ),
          _VectorRegion(
            'right_arm',
            Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.70, h * 0.39, w * 0.14, h * 0.30), const Radius.circular(14))),
          ),
          _VectorRegion(
            'legs',
            Path()
              ..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx - w * 0.16, h * 0.68, w * 0.13, h * 0.25), const Radius.circular(10)))
              ..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx + w * 0.03, h * 0.68, w * 0.13, h * 0.25), const Radius.circular(10))),
          ),
          _VectorRegion(
            'chest_armor',
            Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx - w * 0.19, h * 0.37, w * 0.38, h * 0.33), const Radius.circular(16))),
          ),
          _VectorRegion(
            'arc_core',
            Path()..addOval(Rect.fromCircle(center: Offset(cx, h * 0.51), radius: w * 0.085)),
          ),
          _VectorRegion(
            'helmet',
            Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx - w * 0.15, h * 0.08, w * 0.30, h * 0.28), const Radius.circular(24))),
          ),
          _VectorRegion(
            'faceplate',
            Path()
              ..moveTo(cx - w * 0.10, h * 0.15)
              ..lineTo(cx, h * 0.19)
              ..lineTo(cx + w * 0.10, h * 0.15)
              ..lineTo(cx + w * 0.09, h * 0.32)
              ..lineTo(cx - w * 0.09, h * 0.32)
              ..close(),
          ),
        ];

      case 'super_kid':
      case 'svg_super_kid':
        return [
          _VectorRegion(
            'cape',
            Path()
              ..moveTo(cx - w * 0.18, h * 0.38)
              ..lineTo(cx + w * 0.18, h * 0.38)
              ..lineTo(w * 0.84, h * 0.88)
              ..lineTo(w * 0.16, h * 0.88)
              ..close(),
          ),
          _VectorRegion(
            'boots',
            Path()
              ..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx - w * 0.14, h * 0.69, w * 0.11, h * 0.24), const Radius.circular(10)))
              ..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx + w * 0.03, h * 0.69, w * 0.11, h * 0.24), const Radius.circular(10))),
          ),
          _VectorRegion(
            'torso',
            Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx - w * 0.17, h * 0.37, w * 0.34, h * 0.34), const Radius.circular(16))),
          ),
          _VectorRegion('chest_star', _starPath(Offset(cx, h * 0.52), w * 0.095, w * 0.045)),
          _VectorRegion('head', Path()..addOval(Rect.fromCircle(center: Offset(cx, h * 0.22), radius: w * 0.14))),
          _VectorRegion(
            'mask',
            Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx - w * 0.12, h * 0.16, w * 0.24, h * 0.085), const Radius.circular(12))),
          ),
        ];

      case 'robot_buddy':
      case 'svg_robot_buddy':
        return [
          _VectorRegion('antenna_ball', Path()..addOval(Rect.fromCircle(center: Offset(cx, h * 0.09), radius: w * 0.055))),
          _VectorRegion(
            'left_arm',
            Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.14, h * 0.42, w * 0.13, h * 0.27), const Radius.circular(10))),
          ),
          _VectorRegion(
            'right_arm',
            Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.73, h * 0.42, w * 0.13, h * 0.27), const Radius.circular(10))),
          ),
          _VectorRegion(
            'feet',
            Path()
              ..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx - w * 0.17, h * 0.74, w * 0.14, h * 0.18), const Radius.circular(10)))
              ..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx + w * 0.03, h * 0.74, w * 0.14, h * 0.18), const Radius.circular(10))),
          ),
          _VectorRegion(
            'body',
            Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx - w * 0.22, h * 0.40, w * 0.44, h * 0.36), const Radius.circular(18))),
          ),
          _VectorRegion(
            'tummy_panel',
            Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx - w * 0.13, h * 0.48, w * 0.26, h * 0.18), const Radius.circular(10))),
          ),
          _VectorRegion(
            'head',
            Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx - w * 0.19, h * 0.15, w * 0.38, h * 0.23), const Radius.circular(16))),
          ),
          _VectorRegion(
            'visor',
            Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx - w * 0.13, h * 0.19, w * 0.26, h * 0.10), const Radius.circular(10))),
          ),
        ];

      case 'dino_buddy':
      case 'svg_dino_buddy':
        return [
          _VectorRegion(
            'tail',
            Path()
              ..moveTo(w * 0.30, h * 0.58)
              ..quadraticBezierTo(w * 0.08, h * 0.56, w * 0.10, h * 0.72)
              ..quadraticBezierTo(w * 0.22, h * 0.78, w * 0.36, h * 0.70)
              ..close(),
          ),
          _VectorRegion(
            'spikes',
            Path()
              ..moveTo(w * 0.34, h * 0.44)
              ..lineTo(w * 0.38, h * 0.30)
              ..lineTo(w * 0.46, h * 0.42)
              ..lineTo(w * 0.52, h * 0.28)
              ..lineTo(w * 0.58, h * 0.42)
              ..close(),
          ),
          _VectorRegion(
            'legs',
            Path()
              ..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.34, h * 0.72, w * 0.11, h * 0.18), const Radius.circular(10)))
              ..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.53, h * 0.72, w * 0.11, h * 0.18), const Radius.circular(10))),
          ),
          _VectorRegion('body', Path()..addOval(Rect.fromCenter(center: Offset(w * 0.49, h * 0.59), width: w * 0.42, height: h * 0.36))),
          _VectorRegion('belly', Path()..addOval(Rect.fromCenter(center: Offset(w * 0.53, h * 0.62), width: w * 0.22, height: h * 0.22))),
          _VectorRegion('head', Path()..addOval(Rect.fromCircle(center: Offset(w * 0.68, h * 0.32), radius: w * 0.16))),
        ];

      case 'unicorn':
      case 'svg_unicorn':
        return [
          _VectorRegion(
            'tail',
            Path()
              ..moveTo(w * 0.26, h * 0.58)
              ..cubicTo(w * 0.08, h * 0.52, w * 0.08, h * 0.78, w * 0.22, h * 0.80)
              ..quadraticBezierTo(w * 0.28, h * 0.70, w * 0.28, h * 0.60)
              ..close(),
          ),
          _VectorRegion(
            'legs',
            Path()
              ..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.30, h * 0.70, w * 0.09, h * 0.20), const Radius.circular(8)))
              ..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.55, h * 0.70, w * 0.09, h * 0.20), const Radius.circular(8))),
          ),
          _VectorRegion('body', Path()..addOval(Rect.fromCenter(center: Offset(w * 0.46, h * 0.60), width: w * 0.42, height: h * 0.30))),
          _VectorRegion(
            'wing',
            Path()
              ..moveTo(w * 0.42, h * 0.54)
              ..quadraticBezierTo(w * 0.24, h * 0.30, w * 0.54, h * 0.44)
              ..close(),
          ),
          _VectorRegion(
            'mane',
            Path()
              ..moveTo(w * 0.60, h * 0.24)
              ..quadraticBezierTo(w * 0.44, h * 0.32, w * 0.50, h * 0.50)
              ..lineTo(w * 0.64, h * 0.42)
              ..close(),
          ),
          _VectorRegion('head', Path()..addOval(Rect.fromCircle(center: Offset(w * 0.69, h * 0.34), radius: w * 0.14))),
          _VectorRegion(
            'horn',
            Path()
              ..moveTo(w * 0.68, h * 0.21)
              ..lineTo(w * 0.76, h * 0.06)
              ..lineTo(w * 0.77, h * 0.23)
              ..close(),
          ),
        ];

      case 'castle':
      case 'svg_castle':
        return [
          _VectorRegion(
            'flag',
            Path()
              ..moveTo(cx, h * 0.14)
              ..lineTo(cx + w * 0.16, h * 0.20)
              ..lineTo(cx, h * 0.26)
              ..close(),
          ),
          _VectorRegion(
            'left_roof',
            Path()
              ..moveTo(w * 0.14, h * 0.38)
              ..lineTo(w * 0.24, h * 0.18)
              ..lineTo(w * 0.34, h * 0.38)
              ..close(),
          ),
          _VectorRegion(
            'right_roof',
            Path()
              ..moveTo(w * 0.66, h * 0.38)
              ..lineTo(w * 0.76, h * 0.18)
              ..lineTo(w * 0.86, h * 0.38)
              ..close(),
          ),
          _VectorRegion('left_tower', Path()..addRect(Rect.fromLTWH(w * 0.15, h * 0.38, w * 0.18, h * 0.48))),
          _VectorRegion('right_tower', Path()..addRect(Rect.fromLTWH(w * 0.67, h * 0.38, w * 0.18, h * 0.48))),
          _VectorRegion('main_wall', Path()..addRect(Rect.fromLTWH(w * 0.33, h * 0.46, w * 0.34, h * 0.40))),
          _VectorRegion(
            'arch_door',
            Path()..addRRect(RRect.fromRectAndCorners(Rect.fromLTWH(cx - w * 0.08, h * 0.62, w * 0.16, h * 0.24), topLeft: const Radius.circular(24), topRight: const Radius.circular(24))),
          ),
        ];

      case 'flower':
      case 'svg_flower':
        return [
          _VectorRegion('petal_top', Path()..addOval(Rect.fromCircle(center: Offset(cx, h * 0.25), radius: w * 0.13))),
          _VectorRegion('petal_right', Path()..addOval(Rect.fromCircle(center: Offset(w * 0.72, h * 0.45), radius: w * 0.13))),
          _VectorRegion('petal_bottom', Path()..addOval(Rect.fromCircle(center: Offset(cx, h * 0.66), radius: w * 0.13))),
          _VectorRegion('petal_left', Path()..addOval(Rect.fromCircle(center: Offset(w * 0.28, h * 0.45), radius: w * 0.13))),
          _VectorRegion('stem', Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx - w * 0.04, h * 0.70, w * 0.08, h * 0.26), const Radius.circular(8)))),
          _VectorRegion('center', Path()..addOval(Rect.fromCircle(center: Offset(cx, h * 0.45), radius: w * 0.12))),
        ];

      case 'fish':
      case 'svg_fish':
        return [
          _VectorRegion(
            'tail',
            Path()
              ..moveTo(w * 0.70, cy)
              ..lineTo(w * 0.90, h * 0.26)
              ..lineTo(w * 0.90, h * 0.74)
              ..close(),
          ),
          _VectorRegion(
            'top_fin',
            Path()
              ..moveTo(w * 0.36, h * 0.30)
              ..lineTo(w * 0.48, h * 0.12)
              ..lineTo(w * 0.56, h * 0.30)
              ..close(),
          ),
          _VectorRegion(
            'bottom_fin',
            Path()
              ..moveTo(w * 0.40, h * 0.70)
              ..lineTo(w * 0.50, h * 0.88)
              ..lineTo(w * 0.58, h * 0.70)
              ..close(),
          ),
          _VectorRegion('fish_body', Path()..addOval(Rect.fromCenter(center: Offset(w * 0.44, cy), width: w * 0.56, height: h * 0.44))),
        ];

      case 'rocket':
      case 'svg_rocket':
        return [
          _VectorRegion(
            'nose_cone',
            Path()
              ..moveTo(cx, h * 0.08)
              ..lineTo(cx - w * 0.16, h * 0.34)
              ..lineTo(cx + w * 0.16, h * 0.34)
              ..close(),
          ),
          _VectorRegion(
            'left_fin',
            Path()
              ..moveTo(cx - w * 0.16, h * 0.62)
              ..lineTo(cx - w * 0.32, h * 0.84)
              ..lineTo(cx - w * 0.16, h * 0.80)
              ..close(),
          ),
          _VectorRegion(
            'right_fin',
            Path()
              ..moveTo(cx + w * 0.16, h * 0.62)
              ..lineTo(cx + w * 0.32, h * 0.84)
              ..lineTo(cx + w * 0.16, h * 0.80)
              ..close(),
          ),
          _VectorRegion('rocket_body', Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx - w * 0.16, h * 0.34, w * 0.32, h * 0.46), const Radius.circular(14)))),
          _VectorRegion('window', Path()..addOval(Rect.fromCircle(center: Offset(cx, h * 0.52), radius: w * 0.09))),
        ];

      case 'butterfly':
      case 'svg_butterfly':
      default:
        return [
          _VectorRegion(
            'left_upper_wing',
            Path()
              ..moveTo(cx - w * 0.04, h * 0.46)
              ..cubicTo(w * 0.14, h * 0.08, w * 0.06, h * 0.36, w * 0.14, h * 0.48)
              ..cubicTo(w * 0.22, h * 0.56, cx - w * 0.10, h * 0.52, cx - w * 0.04, h * 0.46)
              ..close(),
          ),
          _VectorRegion(
            'right_upper_wing',
            Path()
              ..moveTo(cx + w * 0.04, h * 0.46)
              ..cubicTo(w * 0.86, h * 0.08, w * 0.94, h * 0.36, w * 0.86, h * 0.48)
              ..cubicTo(w * 0.78, h * 0.56, cx + w * 0.10, h * 0.52, cx + w * 0.04, h * 0.46)
              ..close(),
          ),
          _VectorRegion(
            'left_lower_wing',
            Path()
              ..moveTo(cx - w * 0.04, h * 0.54)
              ..cubicTo(w * 0.14, h * 0.58, w * 0.16, h * 0.86, w * 0.32, h * 0.86)
              ..cubicTo(w * 0.42, h * 0.84, cx - w * 0.06, h * 0.66, cx - w * 0.04, h * 0.54)
              ..close(),
          ),
          _VectorRegion(
            'right_lower_wing',
            Path()
              ..moveTo(cx + w * 0.04, h * 0.54)
              ..cubicTo(w * 0.86, h * 0.58, w * 0.84, h * 0.86, w * 0.68, h * 0.86)
              ..cubicTo(w * 0.58, h * 0.84, cx + w * 0.06, h * 0.66, cx + w * 0.04, h * 0.54)
              ..close(),
          ),
          _VectorRegion('body', Path()..addOval(Rect.fromCenter(center: Offset(cx, h * 0.56), width: w * 0.09, height: h * 0.48))),
          _VectorRegion('head', Path()..addOval(Rect.fromCircle(center: Offset(cx, h * 0.28), radius: w * 0.06))),
        ];
    }
  }

  void _handleCanvasTap(Offset pos, Size canvasSize) {
    final regions = _buildRegions(canvasSize);
    for (final region in regions.reversed) {
      if (region.path.contains(pos)) {
        VoiceService.playSfx(MiloSfx.tap);
        setState(() {
          _history.add((regionId: region.id, prevColor: _regionColors[region.id]));
          _regionColors[region.id] = _selectedColor;
        });
        break;
      }
    }
  }

  void _undo() {
    if (_history.isEmpty) return;
    VoiceService.playSfx(MiloSfx.tap);
    setState(() {
      final last = _history.removeLast();
      if (last.prevColor == null) {
        _regionColors.remove(last.regionId);
      } else {
        _regionColors[last.regionId] = last.prevColor!;
      }
    });
  }

  void _reset() {
    VoiceService.playSfx(MiloSfx.tap);
    setState(() {
      _regionColors.clear();
      _history.clear();
      _completed = false;
    });
  }

  void _finishColoring() {
    if (_regionColors.length < _minRegions) {
      widget.onResult(const ActivityEvaluationResult(
        isComplete: false,
        isGentleRetry: true,
        feedbackEn: 'Let us color a few more parts!',
        feedbackHi: 'चलो थोड़े और हिस्सों में रंग भरें!',
      ));
      return;
    }
    setState(() => _completed = true);
    widget.onResult(ActivityEvaluationResult(
      isComplete: true,
      savedState: {
        'template': _templateKey,
        'regions': _regionColors.map((k, v) => MapEntry(k, v.toARGB32().toRadixString(16))),
      },
    ));
  }

  @override
  Widget build(BuildContext context) {
    final isHi = widget.languageCode == 'hi';
    return ActivityCanvas(
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final side = math.min(constraints.maxWidth, 310.0);
              final canvasSize = Size(side, side * 0.90);
              return GestureDetector(
                onTapUp: (details) => _handleCanvasTap(details.localPosition, canvasSize),
                child: Container(
                  width: canvasSize.width,
                  height: canvasSize.height,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFE2E8F0), width: 2),
                  ),
                  child: CustomPaint(
                    size: canvasSize,
                    painter: _ColoringPainter(
                      templateKey: _templateKey,
                      regions: _buildRegions(canvasSize),
                      fills: Map<String, Color>.from(_regionColors),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: _palette.map((color) {
              final isSelected = _selectedColor == color;
              return GestureDetector(
                onTap: () {
                  VoiceService.playSfx(MiloSfx.tap);
                  setState(() => _selectedColor = color);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: isSelected ? 48 : 42,
                  height: isSelected ? 48 : 42,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? const Color(0xFF0F172A) : Colors.white,
                      width: isSelected ? 4 : 2.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: isSelected ? const Icon(Icons.brush_rounded, color: Colors.white, size: 20) : null,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: _history.isEmpty ? null : _undo,
                icon: const Icon(Icons.undo_rounded, size: 18),
                label: Text(isHi ? 'पीछे' : 'Undo'),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: _regionColors.isEmpty ? null : _reset,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(isHi ? 'साफ करें' : 'Reset'),
              ),
              const Spacer(),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _completed ? const Color(0xFF15803D) : const Color(0xFF4F46E5),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
                onPressed: _finishColoring,
                icon: const Icon(Icons.check_circle_rounded, size: 18),
                label: Text(isHi ? 'सहेजें!' : 'Save Art!'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ColoringPainter extends CustomPainter {
  final String templateKey;
  final List<_VectorRegion> regions;
  final Map<String, Color> fills;

  const _ColoringPainter({
    required this.templateKey,
    required this.regions,
    required this.fills,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    final strokePaint = Paint()
      ..color = const Color(0xFF0F172A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeJoin = StrokeJoin.round;

    for (final region in regions) {
      final fillColor = fills[region.id] ?? Colors.white;
      canvas.drawPath(region.path, Paint()..color = fillColor);
      canvas.drawPath(region.path, strokePaint);
    }

    // Expressive cartoon details overlaid cleanly without blocking region fills
    final eyeGlow = Paint()..color = const Color(0xFFE0F2FE);
    final darkInk = Paint()
      ..color = const Color(0xFF0F172A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    final dotPaint = Paint()..color = const Color(0xFF0F172A);

    switch (templateKey) {
      case 'iron_hero':
      case 'svg_iron_hero':
        // Glowing visor eye slits
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(cx - w * 0.08, h * 0.21, w * 0.055, h * 0.025), const Radius.circular(4)),
          eyeGlow,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(cx + w * 0.025, h * 0.21, w * 0.055, h * 0.025), const Radius.circular(4)),
          eyeGlow,
        );
        canvas.drawCircle(Offset(cx, h * 0.51), w * 0.045, eyeGlow);
        break;
      case 'super_kid':
      case 'svg_super_kid':
        canvas.drawCircle(Offset(cx - w * 0.045, h * 0.20), 4, dotPaint);
        canvas.drawCircle(Offset(cx + w * 0.045, h * 0.20), 4, dotPaint);
        canvas.drawArc(Rect.fromCenter(center: Offset(cx, h * 0.25), width: w * 0.08, height: h * 0.05), 0.1, math.pi - 0.2, false, darkInk);
        break;
      case 'robot_buddy':
      case 'svg_robot_buddy':
        canvas.drawLine(Offset(cx, h * 0.15), Offset(cx, h * 0.115), darkInk);
        canvas.drawCircle(Offset(cx - w * 0.05, h * 0.24), 4.5, dotPaint);
        canvas.drawCircle(Offset(cx + w * 0.05, h * 0.24), 4.5, dotPaint);
        canvas.drawLine(Offset(cx - w * 0.05, h * 0.32), Offset(cx + w * 0.05, h * 0.32), darkInk);
        break;
      case 'dino_buddy':
      case 'svg_dino_buddy':
        canvas.drawCircle(Offset(w * 0.72, h * 0.29), 4.5, dotPaint);
        canvas.drawArc(Rect.fromCenter(center: Offset(w * 0.73, h * 0.35), width: w * 0.10, height: h * 0.05), 0.1, math.pi - 0.2, false, darkInk);
        break;
      case 'unicorn':
      case 'svg_unicorn':
        canvas.drawCircle(Offset(w * 0.72, h * 0.31), 4.5, dotPaint);
        canvas.drawArc(Rect.fromCenter(center: Offset(w * 0.74, h * 0.37), width: w * 0.08, height: h * 0.04), 0.1, math.pi - 0.2, false, darkInk);
        break;
      case 'fish':
      case 'svg_fish':
        canvas.drawCircle(Offset(w * 0.28, h * 0.44), 5, dotPaint);
        break;
      case 'flower':
      case 'svg_flower':
        canvas.drawCircle(Offset(cx - w * 0.04, h * 0.43), 3.5, dotPaint);
        canvas.drawCircle(Offset(cx + w * 0.04, h * 0.43), 3.5, dotPaint);
        canvas.drawArc(Rect.fromCenter(center: Offset(cx, h * 0.47), width: w * 0.08, height: h * 0.05), 0.1, math.pi - 0.2, false, darkInk);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _ColoringPainter oldDelegate) => true;
}
