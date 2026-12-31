import 'package:flutter/material.dart';
import '../../../core/voice_service.dart';
import '../engine/activity_renderer.dart';
import '../models/toddler_activity_models.dart';
import '../widgets/activity_canvas.dart';

class AnimalRecognitionActivity extends StatefulWidget implements ActivityRendererContract {
  @override
  final ToddlerActivityModel activity;
  @override
  final String languageCode;
  @override
  final OnActivityCompleted onResult;

  const AnimalRecognitionActivity({
    super.key,
    required this.activity,
    required this.languageCode,
    required this.onResult,
  });

  @override
  State<AnimalRecognitionActivity> createState() => _AnimalRecognitionActivityState();
}

class _AnimalRecognitionActivityState extends State<AnimalRecognitionActivity> {
  String? _solvedId;
  String? _retryId;

  @override
  Widget build(BuildContext context) {
    final isHi = widget.languageCode == 'hi';
    final animals = ((widget.activity.configJson['animals'] as List?) ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final correctId = (widget.activity.answerJson['correct_id'] as String?) ??
        (widget.activity.configJson['target_id'] as String?) ??
        '';

    return ActivityCanvas(
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.0,
        ),
        itemCount: animals.length,
        itemBuilder: (context, idx) {
          final a = animals[idx];
          final id = a['id'] as String;
          final name = isHi ? (a['name_hi'] ?? a['name_en']) : a['name_en'];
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
                  widget.onResult(ActivityEvaluationResult(isComplete: true, savedState: {'animal': id}));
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
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isSolved
                        ? const Color(0xFF15803D)
                        : (isRetry ? const Color(0xFFF97316) : const Color(0xFFCBD5E1)),
                    width: isSolved ? 3.5 : 2,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text((a['emoji'] as String?) ?? '🐘', style: const TextStyle(fontSize: 54)),
                    const SizedBox(height: 8),
                    Text(
                      name.toString(),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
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
