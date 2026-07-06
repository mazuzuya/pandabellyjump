import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pandabelly/game/models/frame_data.dart';
import 'package:pandabelly/game/constants.dart';

void main() {
  testWidgets('test load JSON files', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp());
    bool allOk = true;
    for (final entry in frameUrls.entries) {
      try {
        final manifest = await FrameManifest.load(entry.value);
        debugPrint('OK: ${entry.key} - ${manifest.frames.length} frames, ${manifest.animations.length} anims');
      } catch (e) {
        allOk = false;
        debugPrint('FAIL JSON: ${entry.key} - $e');
      }
    }
    expect(allOk, isTrue);
  });
}
