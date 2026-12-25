import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show LicensePage;
import 'package:qr_stamp/features/about/domain/privacy_policy.dart';

import '../helpers/editor.dart';
import '../helpers/print_fonts.dart';

void main() {
  setUpAll(loadPrintFonts);

  testWidgets('shows the privacy policy and the licences', (tester) async {
    final editor = Editor(tester);
    await editor.open(const Size(390, 844));
    await editor.tap(find.text('Privacy'));
    for (final (title: _, :text) in privacyPolicy) {
      expect(find.textContaining(text), findsOneWidget);
    }
    await editor.tap(control('Licences'));
    expect(find.byType(LicensePage), findsOneWidget);
  });

  test('says the same as the web page for Google Play', () {
    final page = File('assets/play_store/privacy_policy.html')
        .readAsStringSync()
        .replaceAll(RegExp(r'\s+'), ' ');
    for (final (:title, :text) in privacyPolicy) {
      expect(page, contains(title));
      expect(page, contains(text));
    }
  });
}
