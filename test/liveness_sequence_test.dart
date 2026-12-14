import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_mobile/features/identity/domain/liveness_sequence.dart';

void main() {
  group('LivenessSequence', () {
    test('passes only after all five prompts are completed', () {
      final sequence = LivenessSequence(random: Random(7));
      expect(sequence.currentPrompt, isNotNull);
      for (var i = 0; i < 5; i++) {
        sequence.completeCurrent();
      }
      expect(sequence.completed, 5);
      expect(sequence.isComplete, isTrue);
      expect(sequence.currentPrompt, isNull);
    });

    test('records a forced failed check and ignores further completion', () {
      final sequence = LivenessSequence(random: Random(7));
      sequence.completeCurrent(forceFailure: true);
      sequence.completeCurrent();
      expect(sequence.failed, isTrue);
      expect(sequence.completed, 0);
      expect(sequence.isComplete, isFalse);
    });

    test('timeout is terminal until retry', () {
      final sequence = LivenessSequence(random: Random(7));
      sequence.timeout();
      sequence.completeCurrent();
      expect(sequence.timedOut, isTrue);
      expect(sequence.completed, 0);
      sequence.retry();
      expect(sequence.timedOut, isFalse);
      expect(sequence.failed, isFalse);
      expect(sequence.completed, 0);
      expect(sequence.currentPrompt, isNotNull);
    });
  });
}
