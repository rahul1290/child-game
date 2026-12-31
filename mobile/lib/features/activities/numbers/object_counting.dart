import 'package:flutter/material.dart';
import '../../../core/json_parsers.dart';
import '../../../core/voice_service.dart';
import '../engine/activity_renderer.dart';
import '../models/toddler_activity_models.dart';
import '../widgets/activity_canvas.dart';

class ToddlerObjectCountingActivity extends StatefulWidget implements ActivityRendererContract {
  @override
  final ToddlerActivityModel activity;
  @override
  final String languageCode;
  @override
  final OnActivityCompleted onResult;

  const ToddlerObjectCountingActivity({
    super.key,
    required this.activity,
    required this.languageCode,
    required this.onResult,
  });

  @override
  State<ToddlerObjectCountingActivity> createState() => _ToddlerObjectCountingActivityState();
}

class _ToddlerObjectCountingActivityState extends State<ToddlerObjectCountingActivity> {
  final Set<int> _tappedIndices = {};
  int? _selectedNumber;

  @override
  Widget build(BuildContext context) {
    final emoji = (widget.activity.configJson['object_emoji'] as String?) ?? '🍎';
    final targetCount = parseJsonNullableInt(widget.activity.configJson['target_count']) ?? 5;
    final choices = ((widget.activity.configJson['choices'] as List?) ?? [3, targetCount, targetCount + 2])
        .map((e) => parseJsonInt(e))
        .toList();
    final isHi = widget.languageCode == 'hi';

    return ActivityCanvas(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFE0F2FE),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              isHi ? 'गिनती: ${_tappedIndices.length}' : 'Counted: ${_tappedIndices.length}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF0369A1)),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            alignment: WrapAlignment.center,
            children: List.generate(targetCount, (i) {
              final tapped = _tappedIndices.contains(i);
              return GestureDetector(
                onTap: () {
                  VoiceService.playSfx(MiloSfx.tap);
                  setState(() => _tappedIndices.add(i));
                  VoiceService.speak('${_tappedIndices.length}', widget.languageCode);
                },
                child: AnimatedScale(
                  scale: tapped ? 1.15 : 1.0,
                  duration: const Duration(milliseconds: 180),
                  child: Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: tapped ? const Color(0xFFFEF08A) : const Color(0xFFF8FAFC),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: tapped ? const Color(0xFFF59E0B) : const Color(0xFFCBD5E1),
                        width: 2.5,
                      ),
                    ),
                    child: Center(
                      child: Text(emoji, style: const TextStyle(fontSize: 38)),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: choices.map((numVal) {
              final isRight = _selectedNumber == numVal && numVal == targetCount;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Material(
                  color: isRight ? const Color(0xFF15803D) : const Color(0xFF4F46E5),
                  borderRadius: BorderRadius.circular(22),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: () {
                      setState(() => _selectedNumber = numVal);
                      if (numVal == targetCount) {
                        widget.onResult(ActivityEvaluationResult(isComplete: true, savedState: {'count': numVal}));
                      } else {
                        widget.onResult(const ActivityEvaluationResult(
                          isComplete: false,
                          isGentleRetry: true,
                          feedbackEn: 'Tap each one and count again!',
                          feedbackHi: 'चलो फिर से एक-एक करके गिनते हैं!',
                        ));
                      }
                    },
                    child: SizedBox(
                      width: 72,
                      height: 68,
                      child: Center(
                        child: Text(
                          '$numVal',
                          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white),
                        ),
                      ),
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
