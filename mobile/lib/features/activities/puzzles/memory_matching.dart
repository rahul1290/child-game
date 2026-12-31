import 'package:flutter/material.dart';
import '../../../core/voice_service.dart';
import '../engine/activity_renderer.dart';
import '../models/toddler_activity_models.dart';
import '../widgets/activity_canvas.dart';

class _MemCard {
  final int uid;
  final String pairId;
  final String emoji;
  final String label;
  const _MemCard({required this.uid, required this.pairId, required this.emoji, required this.label});
}

class MemoryMatchingActivity extends StatefulWidget implements ActivityRendererContract {
  @override
  final ToddlerActivityModel activity;
  @override
  final String languageCode;
  @override
  final OnActivityCompleted onResult;

  const MemoryMatchingActivity({
    super.key,
    required this.activity,
    required this.languageCode,
    required this.onResult,
  });

  @override
  State<MemoryMatchingActivity> createState() => _MemoryMatchingActivityState();
}

class _MemoryMatchingActivityState extends State<MemoryMatchingActivity> {
  late final List<_MemCard> _cards;
  final Set<int> _flipped = {};
  final Set<String> _matchedPairs = {};
  bool _lock = false;

  @override
  void initState() {
    super.initState();
    final raw = (widget.activity.configJson['pairs'] as List?) ?? [];
    final cards = <_MemCard>[];
    var uid = 0;
    for (final rawPair in raw) {
      final p = Map<String, dynamic>.from(rawPair as Map);
      final id = p['id'] as String;
      final emoji = (p['emoji'] as String?) ?? '⭐';
      final label = (p['label_en'] as String?) ?? id;
      cards.add(_MemCard(uid: uid++, pairId: id, emoji: emoji, label: label));
      cards.add(_MemCard(uid: uid++, pairId: id, emoji: emoji, label: label));
    }
    cards.shuffle();
    _cards = cards;
  }

  Future<void> _onTapCard(_MemCard card) async {
    if (_lock || _flipped.contains(card.uid) || _matchedPairs.contains(card.pairId)) return;
    VoiceService.playSfx(MiloSfx.tap);
    setState(() => _flipped.add(card.uid));

    final openUnmatched = _cards
        .where((c) => _flipped.contains(c.uid) && !_matchedPairs.contains(c.pairId))
        .toList();

    if (openUnmatched.length == 2) {
      if (openUnmatched[0].pairId == openUnmatched[1].pairId) {
        VoiceService.playSfx(MiloSfx.correct);
        setState(() => _matchedPairs.add(openUnmatched[0].pairId));
        if (_matchedPairs.length >= (_cards.length ~/ 2) && _cards.isNotEmpty) {
          widget.onResult(ActivityEvaluationResult(
            isComplete: true,
            savedState: {'pairs': _matchedPairs.length},
          ));
        }
      } else {
        setState(() => _lock = true);
        await Future<void>.delayed(const Duration(milliseconds: 650));
        if (!mounted) return;
        setState(() {
          _flipped.remove(openUnmatched[0].uid);
          _flipped.remove(openUnmatched[1].uid);
          _lock = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ActivityCanvas(
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.95,
        ),
        itemCount: _cards.length,
        itemBuilder: (context, idx) {
          final card = _cards[idx];
          final open = _flipped.contains(card.uid) || _matchedPairs.contains(card.pairId);
          final solved = _matchedPairs.contains(card.pairId);

          return Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => _onTapCard(card),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                decoration: BoxDecoration(
                  color: solved
                      ? const Color(0xFFECFDF5)
                      : (open ? Colors.white : const Color(0xFF6366F1)),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: solved ? const Color(0xFF15803D) : const Color(0xFF4F46E5),
                    width: 2.5,
                  ),
                ),
                child: Center(
                  child: open
                      ? Text(card.emoji, style: const TextStyle(fontSize: 42))
                      : const Text('?', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Colors.white)),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
