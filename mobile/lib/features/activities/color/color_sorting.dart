import 'package:flutter/material.dart';
import '../../../core/voice_service.dart';
import '../engine/activity_renderer.dart';
import '../models/toddler_activity_models.dart';
import '../widgets/activity_canvas.dart';
import '../widgets/draggable_object.dart';
import '../widgets/drop_target.dart';

class ColorSortingActivity extends StatefulWidget implements ActivityRendererContract {
  @override
  final ToddlerActivityModel activity;
  @override
  final String languageCode;
  @override
  final OnActivityCompleted onResult;

  const ColorSortingActivity({
    super.key,
    required this.activity,
    required this.languageCode,
    required this.onResult,
  });

  @override
  State<ColorSortingActivity> createState() => _ColorSortingActivityState();
}

class _ColorSortingActivityState extends State<ColorSortingActivity> {
  late final List<Map<String, dynamic>> _baskets;
  late final List<Map<String, dynamic>> _items;
  final Map<String, String> _sorted = {};
  String? _selectedId;

  @override
  void initState() {
    super.initState();
    _baskets = ((widget.activity.configJson['baskets'] as List?) ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    _items = ((widget.activity.configJson['items'] as List?) ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList()
      ..shuffle();
  }

  Color _parseColor(String? hex) {
    final clean = (hex ?? '#EF4444').replaceFirst('#', '');
    return clean.length == 6 ? Color(int.parse('FF$clean', radix: 16)) : const Color(0xFFEF4444);
  }

  void _dropItem(String itemId, String basketId) {
    final item = _items.firstWhere((e) => e['id'] == itemId, orElse: () => {});
    if (item['basket_id'] == basketId) {
      VoiceService.playSfx(MiloSfx.correct);
      setState(() {
        _sorted[itemId] = basketId;
        _selectedId = null;
      });
      if (_sorted.length >= _items.length && _items.isNotEmpty) {
        widget.onResult(ActivityEvaluationResult(isComplete: true, savedState: _sorted));
      }
    } else {
      setState(() => _selectedId = null);
      widget.onResult(const ActivityEvaluationResult(
        isComplete: false,
        isGentleRetry: true,
        feedbackEn: 'Try the other color basket!',
        feedbackHi: 'दूसरी रंग की टोकरी में कोशिश करें!',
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
            children: _items.map((item) {
              final id = item['id'] as String;
              final label = isHi ? (item['label_hi'] ?? item['label_en']) : item['label_en'];
              return SizedBox(
                width: 122,
                child: ToddlerDraggableObject<String>(
                  data: id,
                  matched: _sorted.containsKey(id),
                  selected: _selectedId == id,
                  onTap: () => setState(() => _selectedId = id),
                  child: Column(
                    children: [
                      Text((item['emoji'] as String?) ?? '🍎', style: const TextStyle(fontSize: 38)),
                      const SizedBox(height: 4),
                      Text(label.toString(), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Row(
            children: _baskets.map((basket) {
              final id = basket['id'] as String;
              final color = _parseColor(basket['color_hex'] as String?);
              final label = isHi ? (basket['label_hi'] ?? basket['label_en']) : basket['label_en'];
              final itemsInside = _items.where((it) => _sorted[it['id']] == id).toList();

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: ToddlerDropTarget<String>(
                    accentColor: color,
                    isMatched: itemsInside.isNotEmpty,
                    onWillAccept: (_) => true,
                    onAccept: (dragId) => _dropItem(dragId, id),
                    onTapFallback: _selectedId != null ? () => _dropItem(_selectedId!, id) : null,
                    child: Column(
                      children: [
                        Text('🧺', style: TextStyle(fontSize: 36, color: color)),
                        Text(label.toString(), style: TextStyle(fontWeight: FontWeight.w900, color: color)),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 4,
                          children: itemsInside
                              .map((it) => Text((it['emoji'] as String?) ?? '', style: const TextStyle(fontSize: 22)))
                              .toList(),
                        ),
                      ],
                    ),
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
