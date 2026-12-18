import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kost_hanna_app/main.dart';

void main() {
  testWidgets('Hanna Kost smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const HannaKostApp());

    // Verifikasi tampilan awal aplikasi
    expect(find.text('HANNA KOST'), findsOneWidget);
  });
}