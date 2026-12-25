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
}
