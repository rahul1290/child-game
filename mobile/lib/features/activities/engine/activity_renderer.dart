import 'package:flutter/material.dart';
import '../models/toddler_activity_models.dart';

typedef OnActivityCompleted = void Function(ActivityEvaluationResult result);

/// Common contract implemented by every modular Toddler Activity Renderer.
abstract class ActivityRendererContract extends Widget {
  const ActivityRendererContract({super.key});

  ToddlerActivityModel get activity;
  String get languageCode;
  OnActivityCompleted get onResult;
}
