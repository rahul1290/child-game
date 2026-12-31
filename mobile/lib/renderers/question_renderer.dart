import '../domain/models/app_models.dart';

typedef OnQuestionAnswered = void Function(QuestionEvaluationResult result);

/// Common contract shared across all standard and interactive Flutter renderers.
abstract class QuestionRendererContract {
  QuestionModel get question;
  String get languageCode;
  OnQuestionAnswered get onAnswered;
}

String emojiForAssetKey(String? assetKey) {
  switch (assetKey) {
    case 'red_apple':
      return '🍎';
    case 'mango':
      return '🥭';
    case 'lion':
      return '🦁';
    case 'elephant':
      return '🐘';
    case 'shape_circle':
      return '🔵';
    case 'shape_triangle':
      return '🔺';
    case 'shape_star':
      return '⭐';
    case 'shape_square':
      return '🟦';
    case 'number_block':
      return '🔢';
    case 'candy':
      return '🍬';
    case 'milo':
      return '🦉';
    default:
      return '✨';
  }
}
