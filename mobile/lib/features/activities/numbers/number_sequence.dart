import 'package:flutter/material.dart';
import '../../../core/json_parsers.dart';
import '../../../core/voice_service.dart';
import '../engine/activity_renderer.dart';
import '../models/toddler_activity_models.dart';
import '../widgets/activity_canvas.dart';
import '../widgets/draggable_object.dart';
import '../widgets/drop_target.dart';

/// Handles both `number_sequence` (complete 1, 2, ?, 4) and `count_and_drag`
/// (drag N bananas into a picnic basket).
class NumberSequenceAndDragActivity extends StatefulWidget implements ActivityRendererContract {
  @override
  final ToddlerActivityModel activity;
  @override
  final String languageCode;
  @override
  final OnActivityCompleted onResult;

  const NumberSequenceAndDragActivity({
    super.key,
    required this.activity,
    required this.languageCode,
    required this.onResult,
  });

  @override
  State<NumberSequenceAndDragActivity> createState() => _NumberSequenceAndDragActivityState();
}

class _NumberSequenceAndDragActivityState extends State<NumberSequenceAndDragActivity> {
  final Set<int> _draggedIndices = {};
  int? _pickedSequenceNum;

  @override
  Widget build(BuildContext context) {
    final isHi = widget.languageCode == 'hi';
    if (widget.activity.activityType == 'count_and_drag') {
      final emoji = (widget.activity.configJson['object_emoji'] as String?) ?? '🍌';
      final total = parseJsonNullableInt(widget.activity.configJson['total_available']) ?? 6;
      final target = parseJsonNullableInt(widget.activity.configJson['target_count']) ?? 4;
      final basketLabel = isHi
          ? (widget.activity.configJson['basket_label_hi'] ?? 'टोकरी')
          : (widget.activity.configJson['basket_label_en'] ?? 'Basket');

      return ActivityCanvas(
        child: Column(
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: List.generate(total, (idx) {
                final inside = _draggedIndices.contains(idx);
                return SizedBox(
                  width: 72,
                  child: ToddlerDraggableObject<int>(
                    data: idx,
                    matched: inside,
                    onTap: () {
                      if (_draggedIndices.length < target) {
                        setState(() => _draggedIndices.add(idx));
                        VoiceService.speak('${_draggedIndices.length}', widget.languageCode);
                        if (_draggedIndices.length == target) {
                          widget.onResult(ActivityEvaluationResult(isComplete: true, savedState: {'count': target}));
                        }
                      }
                    },
                    child: Center(child: Text(emoji, style: const TextStyle(fontSize: 34))),
                  ),
                );
              }),
            ),
            const SizedBox(height: 18),
            ToddlerDropTarget<int>(
              accentColor: const Color(0xFFF59E0B),
              isMatched: _draggedIndices.length == target,
              onWillAccept: (_) => _draggedIndices.length < target,
              onAccept: (idx) {
                VoiceService.playSfx(MiloSfx.correct);
                setState(() => _draggedIndices.add(idx));
                VoiceService.speak('${_draggedIndices.length}', widget.languageCode);
                if (_draggedIndices.length == target) {
                  widget.onResult(ActivityEvaluationResult(isComplete: true, savedState: {'count': target}));
                }
              },
              child: Column(
                children: [
                  Text('🧺  ${_draggedIndices.length} / $target',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 6),
                  Text(basketLabel.toString(), style: const TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 4,
                    children: _draggedIndices
                        .map((_) => Text(emoji, style: const TextStyle(fontSize: 24)))
                        .toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Number Sequence mode (e.g. 1, 2, ?, 4)
    final seq = ((widget.activity.configJson['sequence'] as List?) ?? ['1', '2', '?', '4'])
        .map((e) => e.toString())
        .toList();
    final options = ((widget.activity.configJson['options'] as List?) ?? [2, 3, 5])
        .map((e) => parseJsonInt(e))
        .toList();
    final correctVal = parseJsonNullableInt(widget.activity.answerJson['correct_value']) ?? 3;

    return ActivityCanvas(
      child: Column(
        children: [
          Wrap(
            spacing: 10,
            alignment: WrapAlignment.center,
            children: seq.map((token) {
              final isGap = token == '?';
              final display = isGap && _pickedSequenceNum == correctVal ? '$correctVal' : token;
              return Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: isGap ? const Color(0xFFFEF08A) : const Color(0xFFE0F2FE),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isGap ? const Color(0xFFF59E0B) : const Color(0xFF38BDF8),
                    width: 2.5,
                  ),
                ),
                child: Center(
                  child: Text(
                    display,
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 12,
            alignment: WrapAlignment.center,
            children: options.map((val) {
              return ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _pickedSequenceNum == val && val == correctVal
                      ? const Color(0xFF15803D)
                      : const Color(0xFF4F46E5),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(68, 64),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: () {
                  VoiceService.playSfx(MiloSfx.tap);
                  setState(() => _pickedSequenceNum = val);
                  if (val == correctVal) {
                    widget.onResult(ActivityEvaluationResult(isComplete: true, savedState: {'value': val}));
                  } else {
                    widget.onResult(const ActivityEvaluationResult(isComplete: false, isGentleRetry: true));
                  }
                },
                child: Text('$val', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
