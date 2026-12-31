import 'package:flutter/material.dart';
import '../core/localization.dart';
import '../domain/models/app_models.dart';
import 'question_renderer.dart';

class DragDropRenderer extends StatefulWidget implements QuestionRendererContract {
  @override
  final QuestionModel question;
  @override
  final String languageCode;
  @override
  final OnQuestionAnswered onAnswered;

  const DragDropRenderer({
    super.key,
    required this.question,
    required this.languageCode,
    required this.onAnswered,
  });

  @override
  State<DragDropRenderer> createState() => _DragDropRendererState();
}

class _DragDropRendererState extends State<DragDropRenderer> {
  final Map<String, String> _placements = {};
  String? _selectedDraggable;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(widget.languageCode);
    final cfg = widget.question.interactionConfig ?? {};
    final draggables = ((cfg['draggables'] as List?) ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final dropZones = ((cfg['drop_zones'] as List?) ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final expectedMappings = Map<String, dynamic>.from(
      ((cfg['answer'] as Map?)?['mappings'] as Map?) ?? {},
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: draggables.map((d) {
            final id = d['id'] as String;
            final label = widget.languageCode == 'hi'
                ? ((d['label_hi'] as String?) ?? (d['label_en'] as String?) ?? id)
                : ((d['label_en'] as String?) ?? id);
            final placedZone = _placements[id];
            final isSelected = _selectedDraggable == id;

            final card = Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: placedZone != null
                    ? const Color(0xFFECFDF5)
                    : isSelected
                        ? const Color(0xFFEEF2FF)
                        : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected ? const Color(0xFF4F46E5) : const Color(0xFFCBD5E1),
                  width: 2.5,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(emojiForAssetKey(d['asset_key'] as String?), style: const TextStyle(fontSize: 24)),
                  const SizedBox(width: 8),
                  Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                ],
              ),
            );

            return Draggable<String>(
              data: id,
              feedback: Material(color: Colors.transparent, child: card),
              childWhenDragging: Opacity(opacity: 0.4, child: card),
              child: GestureDetector(
                onTap: () => setState(() => _selectedDraggable = id),
                child: card,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 18),
        Row(
          children: dropZones.map((z) {
            final zoneId = z['id'] as String;
            final label = widget.languageCode == 'hi'
                ? ((z['label_hi'] as String?) ?? (z['label_en'] as String?) ?? zoneId)
                : ((z['label_en'] as String?) ?? zoneId);
            final assignedItems = _placements.entries
                .where((e) => e.value == zoneId)
                .map((e) => e.key)
                .toList();

            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: DragTarget<String>(
                  onAcceptWithDetails: (details) {
                    setState(() {
                      _placements[details.data] = zoneId;
                      _selectedDraggable = null;
                    });
                  },
                  builder: (context, candidateData, rejectedData) {
                    final hovering = candidateData.isNotEmpty;
                    return InkWell(
                      onTap: () {
                        if (_selectedDraggable != null) {
                          setState(() {
                            _placements[_selectedDraggable!] = zoneId;
                            _selectedDraggable = null;
                          });
                        }
                      },
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 110),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: hovering ? const Color(0xFFE0E7FF) : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: hovering ? const Color(0xFF4F46E5) : const Color(0xFF94A3B8),
                            width: 2,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              label,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF4F46E5)),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              assignedItems.isEmpty
                                  ? (widget.languageCode == 'hi' ? 'यहाँ छोड़ें' : 'Drop here')
                                  : assignedItems.join(', '),
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 12, color: Color(0xFF475569)),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          }).toList(),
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
            final isCorrect = expectedMappings.isNotEmpty &&
                _placements.length == expectedMappings.length &&
                expectedMappings.entries.every((e) => _placements[e.key] == e.value);
            widget.onAnswered(QuestionEvaluationResult(
              isCorrect: isCorrect,
              submittedAnswer: {'mappings': Map<String, dynamic>.from(_placements)},
              pointsAwarded: isCorrect ? widget.question.points : 0,
            ));
          },
          child: Text(strings.checkAnswer, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        ),
      ],
    );
  }
}
