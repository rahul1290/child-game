/// Pure evaluation helpers for toddler activities (never punishing!).
class ActivityEvaluator {
  static bool checkAllMatched(Map<String, String> placed, Map<String, String> expected) {
    if (expected.isEmpty || placed.length < expected.length) return false;
    for (final entry in expected.entries) {
      if (placed[entry.key] != entry.value) return false;
    }
    return true;
  }

  static bool checkColoringProgress(Map<String, int> filledRegions, int minRequired) {
    return filledRegions.length >= (minRequired > 0 ? minRequired : 3);
  }

  static bool checkCountTarget(int count, int expected) {
    return count == expected;
  }

  static bool checkChoice(String selectedId, String correctId) {
    return selectedId == correctId;
  }

  static bool checkShapeSet(Set<String> placedShapes, List<String> expectedShapes) {
    return expectedShapes.every(placedShapes.contains);
  }

  static bool checkMemoryPairs(Set<String> matchedIds, int totalPairs) {
    return matchedIds.length >= totalPairs;
  }
}
