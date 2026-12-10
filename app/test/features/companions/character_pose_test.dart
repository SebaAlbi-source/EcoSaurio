import 'dart:io';

import 'package:ecosaurio/core/companions/character_pose.dart';
import 'package:flutter_test/flutter_test.dart';

/// CA7.7: cada animación tiene sus 4 cuadros en assets.
void main() {
  test('las 23 animaciones tienen sus cuadros', () {
    expect(CharacterPose.values, hasLength(23));
    for (final pose in CharacterPose.values) {
      expect(pose.frames, hasLength(CharacterPose.frameCount));
      for (final frame in pose.frames) {
        expect(File(frame).existsSync(), isTrue, reason: frame);
      }
    }
  });
}
