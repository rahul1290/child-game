import 'package:flutter/material.dart';
import '../animals/animal_recognition.dart';
import '../animals/animal_sound.dart';
import '../animals/shadow_matching.dart';
import '../color/color_filling.dart';
import '../color/color_matching.dart';
import '../color/color_sorting.dart';
import '../color/find_color.dart';
import '../models/toddler_activity_models.dart';
import '../numbers/number_matching.dart';
import '../numbers/number_sequence.dart';
import '../numbers/object_counting.dart';
import '../puzzles/memory_matching.dart';
import '../puzzles/pattern_completion.dart';
import '../puzzles/picture_puzzle.dart';
import '../puzzles/tracing.dart';
import '../shapes/shape_matching.dart';
import '../shapes/shape_sorting.dart';
import 'activity_renderer.dart';

/// Central registry mapping all 20 toddler activity_types to modular Flutter renderers.
class ActivityRegistry {
  static Widget build({
    required ToddlerActivityModel activity,
    required String languageCode,
    required OnActivityCompleted onResult,
  }) {
    switch (activity.activityType) {
      case 'color_matching':
        return ColorMatchingActivity(
          key: ValueKey('act_${activity.id}'),
          activity: activity,
          languageCode: languageCode,
          onResult: onResult,
        );
      case 'color_filling':
        return ColorFillingActivity(
          key: ValueKey('act_${activity.id}'),
          activity: activity,
          languageCode: languageCode,
          onResult: onResult,
        );
      case 'color_sorting':
        return ColorSortingActivity(
          key: ValueKey('act_${activity.id}'),
          activity: activity,
          languageCode: languageCode,
          onResult: onResult,
        );
      case 'find_color':
        return FindColorActivity(
          key: ValueKey('act_${activity.id}'),
          activity: activity,
          languageCode: languageCode,
          onResult: onResult,
        );
      case 'object_counting':
        return ToddlerObjectCountingActivity(
          key: ValueKey('act_${activity.id}'),
          activity: activity,
          languageCode: languageCode,
          onResult: onResult,
        );
      case 'number_matching':
        return NumberMatchingActivity(
          key: ValueKey('act_${activity.id}'),
          activity: activity,
          languageCode: languageCode,
          onResult: onResult,
        );
      case 'count_and_drag':
      case 'number_sequence':
        return NumberSequenceAndDragActivity(
          key: ValueKey('act_${activity.id}'),
          activity: activity,
          languageCode: languageCode,
          onResult: onResult,
        );
      case 'shape_matching':
        return ShapeMatchingActivity(
          key: ValueKey('act_${activity.id}'),
          activity: activity,
          languageCode: languageCode,
          onResult: onResult,
        );
      case 'shape_sorting':
        return ShapeSortingActivity(
          key: ValueKey('act_${activity.id}'),
          activity: activity,
          languageCode: languageCode,
          onResult: onResult,
        );
      case 'animal_recognition':
        return AnimalRecognitionActivity(
          key: ValueKey('act_${activity.id}'),
          activity: activity,
          languageCode: languageCode,
          onResult: onResult,
        );
      case 'animal_sound':
        return AnimalSoundActivity(
          key: ValueKey('act_${activity.id}'),
          activity: activity,
          languageCode: languageCode,
          onResult: onResult,
        );
      case 'shadow_matching':
      case 'parent_baby_matching':
        return ShadowAndFamilyMatchingActivity(
          key: ValueKey('act_${activity.id}'),
          activity: activity,
          languageCode: languageCode,
          onResult: onResult,
        );
      case 'memory_matching':
        return MemoryMatchingActivity(
          key: ValueKey('act_${activity.id}'),
          activity: activity,
          languageCode: languageCode,
          onResult: onResult,
        );
      case 'picture_puzzle':
      case 'object_exploration':
      case 'drag_and_drop':
        return PicturePuzzleAndExploreActivity(
          key: ValueKey('act_${activity.id}'),
          activity: activity,
          languageCode: languageCode,
          onResult: onResult,
        );
      case 'tracing':
        return TracingActivity(
          key: ValueKey('act_${activity.id}'),
          activity: activity,
          languageCode: languageCode,
          onResult: onResult,
        );
      case 'pattern_completion':
        return PatternCompletionActivity(
          key: ValueKey('act_${activity.id}'),
          activity: activity,
          languageCode: languageCode,
          onResult: onResult,
        );
      default:
        return FindColorActivity(
          key: ValueKey('act_${activity.id}'),
          activity: activity,
          languageCode: languageCode,
          onResult: onResult,
        );
    }
  }
}
