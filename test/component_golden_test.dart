import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wm_ui/wm_ui.dart';
import 'package:wiremit_mobile/core/tokens.dart';

void main() {
  for (final brightness in Brightness.values) {
    final goldenPath = 'test/goldens/status_chip_${brightness.name}.png';
    testWidgets('status chip renders in $brightness theme', (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 180));
      await tester.pumpWidget(MaterialApp(
        theme: WmTokens.theme(brightness),
        home: const Scaffold(body: Center(child: WmStatusChip('Pending'))),
      ));
      await expectLater(find.byType(MaterialApp),
          matchesGoldenFile('goldens/status_chip_${brightness.name}.png'));
      await tester.binding.setSurfaceSize(null);
    }, skip: !File(goldenPath).existsSync());
  }
}
