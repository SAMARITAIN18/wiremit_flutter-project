import 'dart:math';

/// Deterministic state machine for the deliberately mocked liveness flow.
/// UI code reports a completed pose; this class owns ordering and outcomes.
class LivenessSequence {
  LivenessSequence({Random? random}) : _random = random ?? Random() {
    orderedPrompts = List<String>.of(prompts)..shuffle(_random);
  }

  final Random _random;
  static const List<String> prompts = <String>[
    'Look straight',
    'Blink slowly',
    'Turn your head left',
    'Turn your head right',
    'Smile',
  ];

  late List<String> orderedPrompts;
  int completed = 0;
  bool failed = false;
  bool timedOut = false;
  bool get isComplete =>
      !failed && !timedOut && completed == orderedPrompts.length;
  String? get currentPrompt =>
      isComplete || failed || timedOut ? null : orderedPrompts[completed];

  void completeCurrent({bool forceFailure = false}) {
    if (isComplete || failed || timedOut) return;
    if (forceFailure) {
      failed = true;
      return;
    }
    completed++;
  }

  void timeout() {
    if (!isComplete) timedOut = true;
  }

  void retry() {
    completed = 0;
    failed = false;
    timedOut = false;
    orderedPrompts = List<String>.of(prompts)..shuffle(_random);
  }
}
