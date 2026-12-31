import 'package:flutter/material.dart';
import '../core/localization.dart';
import '../domain/models/app_models.dart';
import 'question_renderer.dart';

class ExplorationRenderer extends StatefulWidget implements QuestionRendererContract {
  @override
  final QuestionModel question;
  @override
  final String languageCode;
  @override
  final OnQuestionAnswered onAnswered;

  const ExplorationRenderer({
    super.key,
    required this.question,
    required this.languageCode,
    required this.onAnswered,
  });

  @override
  State<ExplorationRenderer> createState() => _ExplorationRendererState();
}

class _ExplorationRendererState extends State<ExplorationRenderer> {
  final Set<String> _selectedIds = {};

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(widget.languageCode);
    final cfg = widget.question.interactionConfig ?? {};
    final hotspots = ((cfg['hotspots'] as List?) ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final targetIds = List<String>.from(
      ((cfg['answer'] as Map?)?['target_ids'] as List?) ?? [],
    )..sort();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF7ED),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFFDBA74), width: 2),
          ),
          child: Wrap(
            spacing: 14,
            runSpacing: 14,
            alignment: WrapAlignment.center,
            children: hotspots.map((h) {
              final id = h['id'] as String;
              final label = widget.languageCode == 'hi'
                  ? ((h['label_hi'] as String?) ?? (h['label_en'] as String?) ?? id)
                  : ((h['label_en'] as String?) ?? id);
              final selected = _selectedIds.contains(id);

              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (selected) {
                      _selectedIds.remove(id);
                    } else {
                      _selectedIds.add(id);
                    }
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 100,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: selected ? const Color(0xFFECFDF5) : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: selected ? const Color(0xFF10B981) : const Color(0xFFE2E8F0),
                      width: 2.5,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(emojiForAssetKey(h['asset_key'] as String?), style: const TextStyle(fontSize: 36)),
                      const SizedBox(height: 6),
                      Text(label, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4F46E5),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          ),
          onPressed: () {
            final given = _selectedIds.toList()..sort();
            final isCorrect = targetIds.isNotEmpty &&
                given.length == targetIds.length &&
                List.generate(targetIds.length, (i) => given[i] == targetIds[i]).every((e) => e);
            widget.onAnswered(QuestionEvaluationResult(
              isCorrect: isCorrect,
              submittedAnswer: {'selected_ids': given},
              pointsAwarded: isCorrect ? widget.question.points : 0,
            ));
          },
          child: Text(strings.checkAnswer, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        ),
      ],
    );
  }
}
