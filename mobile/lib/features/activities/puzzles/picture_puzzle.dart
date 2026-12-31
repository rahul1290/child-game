import 'package:flutter/material.dart';
import '../../../core/voice_service.dart';
import '../engine/activity_renderer.dart';
import '../models/toddler_activity_models.dart';
import '../widgets/activity_canvas.dart';
import '../widgets/draggable_object.dart';
import '../widgets/drop_target.dart';

/// Handles `picture_puzzle` (odd one out), `object_exploration` (tap every card),
/// and `drag_and_drop` (match object to its everyday use).
class PicturePuzzleAndExploreActivity extends StatefulWidget implements ActivityRendererContract {
  @override
  final ToddlerActivityModel activity;
  @override
  final String languageCode;
  @override
  final OnActivityCompleted onResult;

  const PicturePuzzleAndExploreActivity({
    super.key,
    required this.activity,
    required this.languageCode,
    required this.onResult,
  });

  @override
  State<PicturePuzzleAndExploreActivity> createState() => _PicturePuzzleAndExploreActivityState();
}

class _PicturePuzzleAndExploreActivityState extends State<PicturePuzzleAndExploreActivity> {
  final Set<String> _exploredIds = {};
  String? _solvedId;
  String? _retryId;
  String? _selectedDragId;
  final Map<String, String> _matched = {};

  @override
  Widget build(BuildContext context) {
    final isHi = widget.languageCode == 'hi';
    final type = widget.activity.activityType;
    final items = ((widget.activity.configJson['items'] as List?) ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    if (type == 'object_exploration') {
      return ActivityCanvas(
        child: Column(
          children: [
            Text(
              isHi
                  ? 'खोजे गए: ${_exploredIds.length} / ${items.length}'
                  : 'Explored: ${_exploredIds.length} / ${items.length}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF0284C7)),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.05,
              ),
              itemCount: items.length,
              itemBuilder: (context, idx) {
                final it = items[idx];
                final id = it['id'] as String;
                final label = isHi ? (it['label_hi'] ?? it['label_en']) : it['label_en'];
                final seen = _exploredIds.contains(id);

                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: () {
                      VoiceService.playSfx(MiloSfx.tap);
                      VoiceService.speak(label.toString(), widget.languageCode);
                      setState(() => _exploredIds.add(id));
                      if (_exploredIds.length >= items.length && items.isNotEmpty) {
                        widget.onResult(ActivityEvaluationResult(
                          isComplete: true,
                          savedState: {'explored': _exploredIds.toList()},
                        ));
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: seen ? const Color(0xFFECFDF5) : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: seen ? const Color(0xFF15803D) : const Color(0xFFCBD5E1),
                          width: seen ? 3 : 2,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text((it['emoji'] as String?) ?? '🍎', style: const TextStyle(fontSize: 48)),
                          const SizedBox(height: 6),
                          Text(label.toString(), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      );
    }

    if (type == 'drag_and_drop') {
      final targets = ((widget.activity.configJson['targets'] as List?) ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      return ActivityCanvas(
        child: Column(
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: items.map((it) {
                final id = it['id'] as String;
                final label = isHi ? (it['label_hi'] ?? it['label_en']) : it['label_en'];
                return SizedBox(
                  width: 110,
                  child: ToddlerDraggableObject<String>(
                    data: id,
                    matched: _matched.containsKey(id),
                    selected: _selectedDragId == id,
                    onTap: () => setState(() => _selectedDragId = id),
                    child: Column(
                      children: [
                        Text((it['emoji'] as String?) ?? '☂️', style: const TextStyle(fontSize: 36)),
                        Text(label.toString(), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: targets.map((t) {
                final tId = t['id'] as String;
                final label = isHi ? (t['label_hi'] ?? t['label_en']) : t['label_en'];
                final done = _matched.containsValue(tId);
                void attempt(String itemId) {
                  final item = items.firstWhere((e) => e['id'] == itemId, orElse: () => {});
                  if (item['target_id'] == tId) {
                    VoiceService.playSfx(MiloSfx.correct);
                    setState(() {
                      _matched[itemId] = tId;
                      _selectedDragId = null;
                    });
                    if (_matched.length >= items.length && items.isNotEmpty) {
                      widget.onResult(ActivityEvaluationResult(isComplete: true, savedState: _matched));
                    }
                  } else {
                    setState(() => _selectedDragId = null);
                    widget.onResult(const ActivityEvaluationResult(isComplete: false, isGentleRetry: true));
                  }
                }

                return SizedBox(
                  width: 110,
                  child: ToddlerDropTarget<String>(
                    accentColor: const Color(0xFFF59E0B),
                    isMatched: done,
                    onWillAccept: (_) => !done,
                    onAccept: attempt,
                    onTapFallback: _selectedDragId != null && !done ? () => attempt(_selectedDragId!) : null,
                    child: Column(
                      children: [
                        Text((t['emoji'] as String?) ?? '🌧️', style: const TextStyle(fontSize: 34)),
                        Text(label.toString(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12.5)),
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

    // Odd-one-out / picture puzzle mode
    final correctId = (widget.activity.answerJson['correct_id'] as String?) ?? '';
    return ActivityCanvas(
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.05,
        ),
        itemCount: items.length,
        itemBuilder: (context, idx) {
          final it = items[idx];
          final id = it['id'] as String;
          final label = isHi ? (it['label_hi'] ?? it['label_en']) : it['label_en'];
          final isSolved = _solvedId == id;
          final isRetry = _retryId == id;

          return Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: () {
                VoiceService.playSfx(MiloSfx.tap);
                if (id == correctId) {
                  setState(() {
                    _solvedId = id;
                    _retryId = null;
                  });
                  widget.onResult(ActivityEvaluationResult(isComplete: true, savedState: {'picked': id}));
                } else {
                  setState(() => _retryId = id);
                  widget.onResult(const ActivityEvaluationResult(isComplete: false, isGentleRetry: true));
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: isSolved
                      ? const Color(0xFFECFDF5)
                      : (isRetry ? const Color(0xFFFFF7ED) : const Color(0xFFF8FAFC)),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: isSolved
                        ? const Color(0xFF15803D)
                        : (isRetry ? const Color(0xFFF97316) : const Color(0xFFCBD5E1)),
                    width: isSolved ? 3 : 2,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text((it['emoji'] as String?) ?? '✈️', style: const TextStyle(fontSize: 48)),
                    const SizedBox(height: 6),
                    Text(label.toString(), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
