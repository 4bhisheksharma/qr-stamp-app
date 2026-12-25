import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:qr_stamp/core/pictures/picture_chooser.dart';
import 'package:qr_stamp/core/pictures/picture_decoder.dart';
import 'package:qr_stamp/features/pictures/domain/entities/own_picture.dart';
import 'package:qr_stamp/features/pictures/domain/repositories/own_picture_repository.dart';

/// Keeps each picture as a file, named after its id.
class FileOwnPictureRepository implements OwnPictureRepository {
  FileOwnPictureRepository({required this._openFolder});

  /// Sharp enough for the largest download.
  static const _side = 1024;
  static const _ending = '.png';

  final Future<Directory> Function() _openFolder;
  final _pictures = <OwnPicture>[];
  late final Future<void> _restored = _restore();

  @override
  List<OwnPicture> get pictures => List.unmodifiable(_pictures);

  @override
  Future<void> restore() => _restored;

  @override
  Future<AddedPicture> add(Uint8List file) async {
    final image = await decodePicture(file, maxSide: _side);
    await _restored;
    final picture = OwnPicture(id: '${DateTime.now().microsecondsSinceEpoch}', image: image);
    _pictures.add(picture);
    final older = _pictures.sublist(0, _overLimit(_pictures.length));
    _pictures.removeRange(0, older.length);

    final isSaved = await _save(picture);
    // Without room for the new one, the saved ones are better kept.
    if (isSaved) await Future.wait([for (final picture in older) _delete(picture.id)]);
    return (id: picture.id, isSaved: isSaved, isReplacing: older.isNotEmpty);
  }

  @override
  Future<bool> remove(String id) {
    _pictures.removeWhere((picture) => picture.id == id);
    return _delete(id);
  }

  static int _overLimit(int count) =>
      count > OwnPictureRepository.limit ? count - OwnPictureRepository.limit : 0;

  Future<void> _restore() async {
    try {
      final folder = await _folder();
      final files = [
        await for (final entry in folder.list())
          if (entry is File && entry.path.endsWith(_ending)) entry,
      ]..sort((a, b) => a.path.compareTo(b.path));
      final restored = await Future.wait(files.skip(_overLimit(files.length)).map(_openSaved));
      _pictures.addAll(restored.nonNulls);
    } on FileSystemException catch (error) {
      debugPrint('Saved pictures could not be found: $error');
    }
  }

  /// Null for a damaged file, so that the others still open.
  Future<OwnPicture?> _openSaved(File file) async {
    try {
      final name = file.uri.pathSegments.last;
      return OwnPicture(
        id: name.substring(0, name.length - _ending.length),
        image: await decodePicture(await file.readAsBytes(), maxSide: _side),
      );
    } on Exception catch (error) {
      if (error is! UnreadablePicture && error is! FileSystemException) rethrow;
      debugPrint('A saved picture could not be opened: ${file.path}');
      return null;
    }
  }

  Future<bool> _save(OwnPicture picture) async {
    try {
      final bytes = await picture.image.toByteData(format: ImageByteFormat.png);
      final file = await _fileOf(picture.id);
      // Written under another name first, so an interruption never leaves half a picture.
      final unfinished = File('${file.path}.part');
      await unfinished.writeAsBytes(bytes!.buffer.asUint8List(), flush: true);
      await unfinished.rename(file.path);
      return true;
    } on FileSystemException catch (error) {
      debugPrint('The picture could not be saved: $error');
      return false;
    }
  }

  Future<bool> _delete(String id) async {
    try {
      final file = await _fileOf(id);
      if (file.existsSync()) await file.delete();
      return true;
    } on FileSystemException catch (error) {
      debugPrint('The picture could not be deleted: $error');
      return false;
    }
  }

  Future<File> _fileOf(String id) async => File('${(await _folder()).path}/$id$_ending');

  Future<Directory> _folder() async =>
      Directory('${(await _openFolder()).path}/pictures').create(recursive: true);
}
