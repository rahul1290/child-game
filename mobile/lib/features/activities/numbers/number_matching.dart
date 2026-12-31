import 'package:flutter/material.dart';
import '../../../core/voice_service.dart';
import '../engine/activity_renderer.dart';
import '../models/toddler_activity_models.dart';
import '../widgets/activity_canvas.dart';

class NumberMatchingActivity extends StatefulWidget implements ActivityRendererContract {
  @override
  final ToddlerActivityModel activity;
  @override
  final String languageCode;
  @override
  final OnActivityCompleted onResult;

  const NumberMatchingActivity({
    super.key,
    required this.activity,
    required this.languageCode,
    required this.onResult,
  });

  @override
  State<NumberMatchingActivity> createState() => _NumberMatchingActivityState();
}

class _NumberMatchingActivityState extends State<NumberMatchingActivity> {
  String? _selectedLeft;
  final Map<String, String> _matched = {};

  @override
  Widget build(BuildContext context) {
    final left = ((widget.activity.configJson['left'] as List?) ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final right = ((widget.activity.configJson['right'] as List?) ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final expected = Map<String, dynamic>.from((widget.activity.answerJson['pairs'] as Map?) ?? {});
    final isHi = widget.languageCode == 'hi';

    return ActivityCanvas(
      child: Row(
        children: [
          Expanded(
            child: Column(
              children: left.map((item) {
                final id = item['id'] as String;
                final label = isHi ? (item['label_hi'] ?? item['label_en']) : item['label_en'];
                final done = _matched.containsKey(id);
                final active = _selectedLeft == id;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: done
                            ? const Color(0xFFDCFCE7)
                            : (active ? const Color(0xFF4F46E5) : const Color(0xFFF1F5F9)),
                        foregroundColor: active ? Colors.white : const Color(0xFF0F172A),
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      ),
                      onPressed: done
                          ? null
                          : () {
                              VoiceService.playSfx(MiloSfx.tap);
                              setState(() => _selectedLeft = id);
                            },
                      child: Text(label.toString(), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              children: right.map((item) {
                final id = item['id'] as String;
                final label = isHi ? (item['label_hi'] ?? item['label_en']) : item['label_en'];
                final done = _matched.containsValue(id);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: done ? const Color(0xFFDCFCE7) : const Color(0xFFFFFBEB),
                        foregroundColor: const Color(0xFF0F172A),
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: const BorderSide(color: Color(0xFFF59E0B), width: 2),
                        ),
                      ),
                      onPressed: done || _selectedLeft == null
                          ? null
                          : () {
                              final leftKey = _selectedLeft!;
                              if (expected[leftKey] == id) {
                                VoiceService.playSfx(MiloSfx.correct);
                                setState(() {
                                  _matched[leftKey] = id;
                                  _selectedLeft = null;
                                });
                                if (_matched.length >= expected.length && expected.isNotEmpty) {
                                  widget.onResult(ActivityEvaluationResult(isComplete: true, savedState: _matched));
                                }
                              } else {
                                setState(() => _selectedLeft = null);
                                widget.onResult(const ActivityEvaluationResult(isComplete: false, isGentleRetry: true));
                              }
                            },
                      child: Text(label.toString(), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
