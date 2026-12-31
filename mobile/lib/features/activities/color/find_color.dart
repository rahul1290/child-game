import 'package:flutter/material.dart';
import '../../../core/voice_service.dart';
import '../engine/activity_renderer.dart';
import '../models/toddler_activity_models.dart';
import '../widgets/activity_canvas.dart';

class FindColorActivity extends StatefulWidget implements ActivityRendererContract {
  @override
  final ToddlerActivityModel activity;
  @override
  final String languageCode;
  @override
  final OnActivityCompleted onResult;

  const FindColorActivity({
    super.key,
    required this.activity,
    required this.languageCode,
    required this.onResult,
  });

  @override
  State<FindColorActivity> createState() => _FindColorActivityState();
}

class _FindColorActivityState extends State<FindColorActivity> {
  String? _solvedId;
  String? _retryId;

  Color _parseColor(String? hex) {
    final clean = (hex ?? '#3B82F6').replaceFirst('#', '');
    return clean.length == 6 ? Color(int.parse('FF$clean', radix: 16)) : const Color(0xFF3B82F6);
  }

  @override
  Widget build(BuildContext context) {
    final isHi = widget.languageCode == 'hi';
    final choices = ((widget.activity.configJson['choices'] as List?) ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final correctId = (widget.activity.answerJson['correct_id'] as String?) ?? '';

    return ActivityCanvas(
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: choices.length >= 4 ? 2 : choices.length.clamp(1, 3),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.92,
        ),
        itemCount: choices.length,
        itemBuilder: (context, idx) {
          final c = choices[idx];
          final id = c['id'] as String;
          final label = isHi ? (c['label_hi'] ?? c['label_en']) : c['label_en'];
          final accent = _parseColor(c['color_hex'] as String?);
          final isSolved = _solvedId == id;
          final isRetry = _retryId == id;

          return Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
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
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isSolved
                      ? const Color(0xFFECFDF5)
                      : (isRetry ? const Color(0xFFFFF7ED) : const Color(0xFFF8FAFC)),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isSolved
                        ? const Color(0xFF15803D)
                        : (isRetry ? const Color(0xFFF97316) : accent.withValues(alpha: 0.7)),
                    width: isSolved ? 3.5 : 2.5,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text((c['emoji'] as String?) ?? '🎨', style: const TextStyle(fontSize: 48)),
                    const SizedBox(height: 8),
                    Text(
                      label.toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                    ),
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
