import 'package:flutter/material.dart';
import '../../../core/voice_service.dart';
import '../engine/activity_renderer.dart';
import '../models/toddler_activity_models.dart';
import '../widgets/activity_canvas.dart';

class AnimalSoundActivity extends StatefulWidget implements ActivityRendererContract {
  @override
  final ToddlerActivityModel activity;
  @override
  final String languageCode;
  @override
  final OnActivityCompleted onResult;

  const AnimalSoundActivity({
    super.key,
    required this.activity,
    required this.languageCode,
    required this.onResult,
  });

  @override
  State<AnimalSoundActivity> createState() => _AnimalSoundActivityState();
}

class _AnimalSoundActivityState extends State<AnimalSoundActivity> {
  String? _solvedId;
  String? _retryId;

  @override
  void initState() {
    super.initState();
    Future.microtask(_playAnimalClip);
  }

  void _playAnimalClip() {
    final soundKey = (widget.activity.configJson['sound_key'] as String?) ?? 'cow';
    final phrase = widget.languageCode == 'hi'
        ? ((widget.activity.configJson['sound_phrase_hi'] as String?) ?? 'माँ! माँ!')
        : ((widget.activity.configJson['sound_phrase_en'] as String?) ?? 'Moooo!');
    VoiceService.playAnimalSound(soundKey, phrase, widget.languageCode);
  }

  @override
  Widget build(BuildContext context) {
    final isHi = widget.languageCode == 'hi';
    final animals = ((widget.activity.configJson['animals'] as List?) ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final correctId = (widget.activity.answerJson['correct_id'] as String?) ?? '';

    return ActivityCanvas(
      child: Column(
        children: [
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF10B981),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            ),
            onPressed: _playAnimalClip,
            icon: const Icon(Icons.volume_up_rounded, size: 28),
            label: Text(
              isHi ? 'जानवर की आवाज़ सुनें 🔊' : 'Play Animal Sound 🔊',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: animals.map((a) {
              final id = a['id'] as String;
              final name = isHi ? (a['name_hi'] ?? a['name_en']) : a['name_en'];
              final isSolved = _solvedId == id;
              final isRetry = _retryId == id;

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(22),
                      onTap: () {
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
                        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 6),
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
                          children: [
                            Text((a['emoji'] as String?) ?? '🐄', style: const TextStyle(fontSize: 48)),
                            const SizedBox(height: 6),
                            Text(
                              name.toString(),
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                            ),
                          ],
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
