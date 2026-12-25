import 'dart:typed_data';

import 'package:qr_stamp/core/constants/app_info.dart';
import 'package:qr_stamp/features/print/domain/entities/print_settings.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_artwork.dart';

/// One pull of the lever: the design as it was at that moment, and what to make of it.
class PrintJob {
  const PrintJob({required this.artwork, required this.settings, required this.caption});

  final StampArtwork artwork;
  final PrintSettings settings;

  /// The words on the stamp, which name the file.
  final String caption;

  PrintedFileType get type => switch (settings.format) {
    PrintFormat.png => PrintedFileType.png,
    PrintFormat.svg => PrintedFileType.svg,
    PrintFormat.sheet => PrintedFileType.pdf,
  };

  /// Null when the stamp is not printed on a sheet.
  SheetSettings? get sheet => settings.format == PrintFormat.sheet ? settings.sheet : null;

  /// Made from the caption, such as "qr-stamp-this-way-in".
  String get name {
    final words = caption
        .toLowerCase()
        .replaceAll(RegExp('[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
    return [AppInfo.fileSlug, if (words.isNotEmpty) words].join('-');
  }
}

enum PrintedFileType {
  png('PNG', 'image/png'),
  svg('SVG', 'image/svg+xml'),
  pdf('PDF', 'application/pdf');

  const PrintedFileType(this.label, this.mimeType);

  final String label;
  final String mimeType;
}

class PrintedFile {
  const PrintedFile({required this.bytes, required this.name, required this.type});

  final Uint8List bytes;

  /// Without its ending.
  final String name;
  final PrintedFileType type;

  String get fullName => '$name.${type.name}';
}
