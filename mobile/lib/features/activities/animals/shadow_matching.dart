import 'package:flutter/material.dart';
import '../../../core/voice_service.dart';
import '../engine/activity_renderer.dart';
import '../models/toddler_activity_models.dart';
import '../widgets/activity_canvas.dart';

/// Handles both `shadow_matching` (silhouettes) and `parent_baby_matching` (homes/babies).
class ShadowAndFamilyMatchingActivity extends StatefulWidget implements ActivityRendererContract {
  @override
  final ToddlerActivityModel activity;
  @override
  final String languageCode;
  @override
  final OnActivityCompleted onResult;

  const ShadowAndFamilyMatchingActivity({
    super.key,
    required this.activity,
    required this.languageCode,
    required this.onResult,
  });

  @override
  State<ShadowAndFamilyMatchingActivity> createState() => _ShadowAndFamilyMatchingActivityState();
}

class _ShadowAndFamilyMatchingActivityState extends State<ShadowAndFamilyMatchingActivity> {
  String? _selectedLeft;
  final Map<String, String> _matched = {};
  late final List<Map<String, dynamic>> _rightItems;

  @override
  void initState() {
    super.initState();
    if (widget.activity.activityType == 'shadow_matching') {
      final animals = ((widget.activity.configJson['animals'] as List?) ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      _rightItems = List<Map<String, dynamic>>.from(animals)..shuffle();
    } else {
      _rightItems = ((widget.activity.configJson['right'] as List?) ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isHi = widget.languageCode == 'hi';
    final isShadow = widget.activity.activityType == 'shadow_matching';
    final leftItems = (isShadow
            ? ((widget.activity.configJson['animals'] as List?) ?? [])
            : ((widget.activity.configJson['left'] as List?) ?? []))
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final expected = Map<String, dynamic>.from((widget.activity.answerJson['pairs'] as Map?) ?? {});

    return ActivityCanvas(
      child: Row(
        children: [
          Expanded(
            child: Column(
              children: leftItems.map((item) {
                final id = item['id'] as String;
                final label = isHi
                    ? (item['label_hi'] ?? item['name_hi'] ?? item['label_en'] ?? item['name_en'])
                    : (item['label_en'] ?? item['name_en']);
                final done = _matched.containsKey(id);
                final selected = _selectedLeft == id;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: done
                        ? const Color(0xFFDCFCE7)
                        : (selected ? const Color(0xFFE0E7FF) : const Color(0xFFF8FAFC)),
                    borderRadius: BorderRadius.circular(18),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: done
                          ? null
                          : () {
                              VoiceService.playSfx(MiloSfx.tap);
                              setState(() => _selectedLeft = id);
                            },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: selected ? const Color(0xFF4F46E5) : const Color(0xFFCBD5E1),
                            width: selected ? 3 : 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text((item['emoji'] as String?) ?? '🐱', style: const TextStyle(fontSize: 32)),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(label.toString(), style: const TextStyle(fontWeight: FontWeight.w900)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              children: _rightItems.map((item) {
                final id = item['id'] as String;
                final label = isHi
                    ? (item['label_hi'] ?? item['name_hi'] ?? item['label_en'] ?? item['name_en'])
                    : (item['label_en'] ?? item['name_en']);
                final done = _matched.containsValue(id);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: done ? const Color(0xFFDCFCE7) : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(18),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: done || _selectedLeft == null
                          ? null
                          : () {
                              final leftKey = _selectedLeft!;
                              final targetExpected = expected[leftKey] ?? leftKey;
                              if (targetExpected == id) {
                                VoiceService.playSfx(MiloSfx.correct);
                                setState(() {
                                  _matched[leftKey] = id;
                                  _selectedLeft = null;
                                });
                                if (_matched.length >= leftItems.length) {
                                  widget.onResult(ActivityEvaluationResult(isComplete: true, savedState: _matched));
                                }
                              } else {
                                setState(() => _selectedLeft = null);
                                widget.onResult(const ActivityEvaluationResult(isComplete: false, isGentleRetry: true));
                              }
                            },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: done ? const Color(0xFF15803D) : const Color(0xFF94A3B8),
                            width: 1.5,
                          ),
                        ),
                        child: isShadow
                            ? Center(
                                child: ColorFiltered(
                                  colorFilter: ColorFilter.mode(
                                    done ? Colors.transparent : const Color(0xFF0F172A),
                                    done ? BlendMode.dst : BlendMode.srcIn,
                                  ),
                                  child: Text((item['emoji'] as String?) ?? '🐱', style: const TextStyle(fontSize: 34)),
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text((item['emoji'] as String?) ?? '🪺', style: const TextStyle(fontSize: 30)),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(label.toString(), style: const TextStyle(fontWeight: FontWeight.w900)),
                                  ),
                                ],
                              ),
                      ),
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
