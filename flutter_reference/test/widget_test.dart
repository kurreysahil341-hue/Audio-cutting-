import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:audio_cutter/main.dart';

void main() {
  testWidgets('AudioCutterApp renders home header and navigation controls',
      (WidgetTester tester) async {
    await tester.pumpWidget(const AudioCutterApp());

    expect(find.text('ऐप निर्माता: साहिल कुर्रे'), findsOneWidget);
    expect(find.text('Audio Cutter'), findsOneWidget);
    expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
    expect(find.text('परमिशन और ऑडियो लोड करें'), findsOneWidget);
    expect(find.text('ऑडियो चुनें'), findsOneWidget);
  });
}
