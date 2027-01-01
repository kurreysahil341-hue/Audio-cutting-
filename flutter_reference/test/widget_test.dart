import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:audio_cutter/main.dart';

void main() {
  testWidgets('AudioCutterApp renders full Home Dashboard and bottom navigation',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const AudioCutterApp());
    await tester.pump();

    expect(find.text('ऐप निर्माता: साहिल कुर्रे'), findsOneWidget);
    expect(find.text('Audio Cutter'), findsOneWidget);
    expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
    expect(find.text('ऑडियो काटें'), findsOneWidget);
    expect(find.text('मेरे कट्स'), findsWidgets);
    expect(find.text('क्लिप्स जोड़ें'), findsOneWidget);
    expect(find.text('रिंगटोन सेट करें'), findsOneWidget);
    expect(find.text('होम'), findsOneWidget);
    expect(find.text('रिंगटोन'), findsOneWidget);
  });
}
