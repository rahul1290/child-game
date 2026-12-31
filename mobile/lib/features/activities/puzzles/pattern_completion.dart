import 'package:flutter/material.dart';
import '../../../core/voice_service.dart';
import '../engine/activity_renderer.dart';
import '../models/toddler_activity_models.dart';
import '../widgets/activity_canvas.dart';

class PatternCompletionActivity extends StatefulWidget implements ActivityRendererContract {
  @override
  final ToddlerActivityModel activity;
  @override
  final String languageCode;
  @override
  final OnActivityCompleted onResult;

  const PatternCompletionActivity({
    super.key,
    required this.activity,
    required this.languageCode,
    required this.onResult,
  });

  @override
  State<PatternCompletionActivity> createState() => _PatternCompletionActivityState();
}

class _PatternCompletionActivityState extends State<PatternCompletionActivity> {
  String? _solvedId;

  @override
  Widget build(BuildContext context) {
    final isHi = widget.languageCode == 'hi';
    final seq = ((widget.activity.configJson['sequence'] as List?) ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final options = ((widget.activity.configJson['options'] as List?) ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final correctId = (widget.activity.answerJson['correct_id'] as String?) ?? '';

    final solvedEmoji = _solvedId != null
        ? (options.firstWhere((o) => o['id'] == _solvedId, orElse: () => {})['emoji'] as String?) ?? '✓'
        : '?';

    return ActivityCanvas(
      child: Column(
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              ...seq.map((s) => Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFCBD5E1), width: 2),
                    ),
                    child: Center(
                      child: Text((s['emoji'] as String?) ?? '🔴', style: const TextStyle(fontSize: 32)),
                    ),
                  )),
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: _solvedId != null ? const Color(0xFFDCFCE7) : const Color(0xFFFEF08A),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _solvedId != null ? const Color(0xFF15803D) : const Color(0xFFF59E0B),
                    width: 2.5,
                  ),
                ),
                child: Center(
                  child: Text(solvedEmoji, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: options.map((opt) {
              final id = opt['id'] as String;
              final label = isHi ? (opt['label_hi'] ?? opt['label_en']) : opt['label_en'];
              final done = _solvedId == id;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Material(
                  color: done ? const Color(0xFFECFDF5) : Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: () {
                      VoiceService.playSfx(MiloSfx.tap);
                      if (id == correctId) {
                        setState(() => _solvedId = id);
                        widget.onResult(ActivityEvaluationResult(isComplete: true, savedState: {'picked': id}));
                      } else {
                        widget.onResult(const ActivityEvaluationResult(isComplete: false, isGentleRetry: true));
                      }
                    },
                    child: Container(
                      width: 118,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: done ? const Color(0xFF15803D) : const Color(0xFFCBD5E1),
                          width: 2.5,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text((opt['emoji'] as String?) ?? '🔴', style: const TextStyle(fontSize: 40)),
                          const SizedBox(height: 4),
                          Text(label.toString(), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                        ],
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
