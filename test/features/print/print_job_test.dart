import 'package:flutter_test/flutter_test.dart';
import 'package:qr_stamp/features/print/domain/entities/print_job.dart';
import 'package:qr_stamp/features/print/domain/entities/print_settings.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_settings.dart';

import '../../helpers/stamp_kit.dart';

void main() {
  test('names the file after the caption', () async {
    final kit = StampKit();
    await kit.load();
    final artwork = await kit.draw(const StampSettings());
    String nameFor(String caption) =>
        PrintJob(artwork: artwork, settings: const PrintSettings(), caption: caption).name;
    expect(nameFor('This way in!'), 'qr-stamp-this-way-in');
    expect(nameFor('  Café & 24/7 '), 'qr-stamp-caf-24-7');
    expect(nameFor(''), 'qr-stamp');
    expect(nameFor('नमस्ते'), 'qr-stamp');
  });
}
