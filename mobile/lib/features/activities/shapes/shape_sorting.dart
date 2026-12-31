import 'package:flutter/material.dart';
import '../../../core/voice_service.dart';
import '../engine/activity_renderer.dart';
import '../models/toddler_activity_models.dart';
import '../widgets/activity_canvas.dart';
import '../widgets/draggable_object.dart';
import '../widgets/drop_target.dart';

class ShapeSortingActivity extends StatefulWidget implements ActivityRendererContract {
  @override
  final ToddlerActivityModel activity;
  @override
  final String languageCode;
  @override
  final OnActivityCompleted onResult;

  const ShapeSortingActivity({
    super.key,
    required this.activity,
    required this.languageCode,
    required this.onResult,
  });

  @override
  State<ShapeSortingActivity> createState() => _ShapeSortingActivityState();
}

class _ShapeSortingActivityState extends State<ShapeSortingActivity> {
  late final List<Map<String, dynamic>> _buckets;
  late final List<Map<String, dynamic>> _items;
  final Map<String, String> _placed = {};
  String? _selectedId;

  @override
  void initState() {
    super.initState();
    _buckets = ((widget.activity.configJson['buckets'] as List?) ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    _items = ((widget.activity.configJson['items'] as List?) ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList()
      ..shuffle();
  }

  void _dropItem(String itemId, String bucketId) {
    final item = _items.firstWhere((e) => e['id'] == itemId, orElse: () => {});
    if (item['bucket_id'] == bucketId) {
      VoiceService.playSfx(MiloSfx.correct);
      setState(() {
        _placed[itemId] = bucketId;
        _selectedId = null;
      });
      if (_placed.length >= _items.length && _items.isNotEmpty) {
        widget.onResult(ActivityEvaluationResult(isComplete: true, savedState: _placed));
      }
    } else {
      setState(() => _selectedId = null);
      widget.onResult(const ActivityEvaluationResult(
        isComplete: false,
        isGentleRetry: true,
        feedbackEn: 'Look at the shape of the object!',
        feedbackHi: 'वस्तु के आकार को देखें!',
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
                  matched: _placed.containsKey(id),
                  selected: _selectedId == id,
                  onTap: () => setState(() => _selectedId = id),
                  child: Column(
                    children: [
                      Text((item['emoji'] as String?) ?? '⭕', style: const TextStyle(fontSize: 38)),
                      const SizedBox(height: 4),
                      Text(label.toString(), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          Row(
            children: _buckets.map((b) {
              final id = b['id'] as String;
              final label = isHi ? (b['label_hi'] ?? b['label_en']) : b['label_en'];
              final itemsInBucket = _items.where((it) => _placed[it['id']] == id).toList();
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: ToddlerDropTarget<String>(
                    accentColor: const Color(0xFF8B5CF6),
                    isMatched: itemsInBucket.isNotEmpty,
                    onWillAccept: (_) => true,
                    onAccept: (dragId) => _dropItem(dragId, id),
                    onTapFallback: _selectedId != null ? () => _dropItem(_selectedId!, id) : null,
                    child: Column(
                      children: [
                        Text(label.toString(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF6D28D9))),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 4,
                          children: itemsInBucket
                              .map((it) => Text((it['emoji'] as String?) ?? '', style: const TextStyle(fontSize: 24)))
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
