import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:qr_stamp/core/pictures/picture_chooser.dart';
import 'package:qr_stamp/core/platform/app_in_front.dart';

/// Chooses from the photo library. Neither Android nor iOS needs to ask for permission for this.
class DevicePictureChooser implements PictureChooser {
  DevicePictureChooser({required this._openFolder, ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  /// How long a recovered picture may take to be copied into the app, and how often to look.
  static const _copyTime = Duration(seconds: 3);
  static const _lookEvery = Duration(milliseconds: 250);

  final Future<Directory> Function() _openFolder;
  final ImagePicker _picker;
  var _isOpen = false;

  /// Can only be asked for once, so every purpose shares the answer.
  late final Future<({PicturePurpose purpose, Uint8List file})?> _lost = _findLost();

  @override
  Future<Uint8List?> choose(PicturePurpose purpose) async {
    // A second tap while the chooser is still opening.
    if (_isOpen) return null;
    _isOpen = true;
    try {
      await _lost;
      await _note(purpose);
      final file = await _picker.pickImage(source: ImageSource.gallery, requestFullMetadata: false);
      return await file?.readAsBytes();
    } on Exception {
      throw const UnreadablePicture();
    } finally {
      _isOpen = false;
      await _note(null);
    }
  }

  @override
  Future<Uint8List?> recover(PicturePurpose purpose) async {
    final lost = await _lost;
    return lost?.purpose == purpose ? lost!.file : null;
  }

  Future<({PicturePurpose purpose, Uint8List file})?> _findLost() async {
    if (defaultTargetPlatform != TargetPlatform.android) return null;
    try {
      final note = await _noteFile();
      if (!note.existsSync()) return null;
      final purpose = PicturePurpose.values.byName(await note.readAsString());
      // Android can restart the app while its chooser is still open on top.
      await untilAppIsInFront();
      final file = await _collectLost();
      await note.delete();
      return file == null ? null : (purpose: purpose, file: file);
    } on Object catch (error) {
      // Nothing is broken by this: the person can choose the picture again.
      debugPrint('The chosen picture could not be recovered: $error');
      return null;
    }
  }

  Future<Uint8List?> _collectLost() async {
    for (var waited = Duration.zero; waited < _copyTime; waited += _lookEvery) {
      final picked = await _picker.retrieveLostData();
      if (!picked.isEmpty) return picked.file?.readAsBytes();
      await Future<void>.delayed(_lookEvery);
    }
    return null;
  }

  /// Leaves a note of what the chooser was opened for, in case the app is closed meanwhile.
  Future<void> _note(PicturePurpose? purpose) async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      final note = await _noteFile();
      if (purpose != null) {
        await note.writeAsString(purpose.name, flush: true);
      } else if (note.existsSync()) {
        await note.delete();
      }
    } on FileSystemException catch (error) {
      debugPrint('Could not note what the picture is for: $error');
    }
  }

  Future<File> _noteFile() async => File('${(await _openFolder()).path}/choosing');
}
