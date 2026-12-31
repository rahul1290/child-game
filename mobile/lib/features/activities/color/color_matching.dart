import 'package:flutter/material.dart';
import '../../../core/voice_service.dart';
import '../engine/activity_renderer.dart';
import '../models/toddler_activity_models.dart';
import '../widgets/activity_canvas.dart';
import '../widgets/draggable_object.dart';
import '../widgets/drop_target.dart';

class ColorMatchingActivity extends StatefulWidget implements ActivityRendererContract {
  @override
  final ToddlerActivityModel activity;
  @override
  final String languageCode;
  @override
  final OnActivityCompleted onResult;

  const ColorMatchingActivity({
    super.key,
    required this.activity,
    required this.languageCode,
    required this.onResult,
  });

  @override
  State<ColorMatchingActivity> createState() => _ColorMatchingActivityState();
}

class _ColorMatchingActivityState extends State<ColorMatchingActivity> {
  late final List<Map<String, dynamic>> _items;
  late final List<Map<String, dynamic>> _targets;
  final Map<String, String> _matched = {};
  String? _selectedItemId;

  @override
  void initState() {
    super.initState();
    final rawItems = (widget.activity.configJson['items'] as List?) ?? [];
    final rawTargets = (widget.activity.configJson['targets'] as List?) ?? [];
    _items = rawItems.map((e) => Map<String, dynamic>.from(e as Map)).toList()..shuffle();
    _targets = rawTargets.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Color _parseColor(String? hex) {
    final clean = (hex ?? '#EF4444').replaceFirst('#', '');
    if (clean.length == 6) return Color(int.parse('FF$clean', radix: 16));
    return const Color(0xFFEF4444);
  }

  void _attemptPlace(String itemId, String targetColorKey) {
    final item = _items.firstWhere((e) => e['id'] == itemId, orElse: () => {});
    final expectedKey = (item['color_key'] as String?) ?? '';
    if (expectedKey == targetColorKey) {
      VoiceService.playSfx(MiloSfx.correct);
      setState(() {
        _matched[targetColorKey] = itemId;
        _selectedItemId = null;
      });
      if (_matched.length >= _targets.length && _targets.isNotEmpty) {
        widget.onResult(ActivityEvaluationResult(
          isComplete: true,
          savedState: {'matched': _matched},
        ));
      }
    } else {
      setState(() => _selectedItemId = null);
      widget.onResult(const ActivityEvaluationResult(
        isComplete: false,
        isGentleRetry: true,
        feedbackEn: 'Almost! Look closely at the color!',
        feedbackHi: 'लगभग सही! रंग को ध्यान से देखें!',
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isHi = widget.languageCode == 'hi';
    final matchedItemIds = _matched.values.toSet();

    return ActivityCanvas(
      child: Column(
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: _items.map((item) {
              final id = item['id'] as String;
              final label = isHi ? (item['label_hi'] ?? item['label_en']) : item['label_en'];
              final color = _parseColor(item['color_hex'] as String?);
              final isMatched = matchedItemIds.contains(id);

              return SizedBox(
                width: 132,
                child: ToddlerDraggableObject<String>(
                  data: id,
                  matched: isMatched,
                  selected: _selectedItemId == id,
                  borderColor: color.withValues(alpha: 0.7),
                  onTap: () => setState(() => _selectedItemId = id),
                  child: Column(
                    children: [
                      Text((item['emoji'] as String?) ?? '🎨', style: const TextStyle(fontSize: 40)),
                      const SizedBox(height: 6),
                      Text(
                        label.toString(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                      ),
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
            children: _targets.map((target) {
              final key = target['color_key'] as String;
              final label = isHi ? (target['label_hi'] ?? target['label_en']) : target['label_en'];
              final color = _parseColor(target['color_hex'] as String?);
              final placedId = _matched[key];
              final placedItem = placedId != null
                  ? _items.firstWhere((e) => e['id'] == placedId, orElse: () => {})
                  : null;

              return SizedBox(
                width: 132,
                child: ToddlerDropTarget<String>(
                  accentColor: color,
                  isMatched: placedId != null,
                  onWillAccept: (_) => placedId == null,
                  onAccept: (draggedId) => _attemptPlace(draggedId, key),
                  onTapFallback: _selectedItemId != null && placedId == null
                      ? () => _attemptPlace(_selectedItemId!, key)
                      : null,
                  child: Column(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        child: Center(
                          child: placedItem != null
                              ? Text((placedItem['emoji'] as String?) ?? '✓', style: const TextStyle(fontSize: 26))
                              : const SizedBox.shrink(),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        label.toString(),
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: color),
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
