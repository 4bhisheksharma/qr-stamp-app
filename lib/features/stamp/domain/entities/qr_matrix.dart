import 'dart:math';
import 'dart:typed_data';

/// What a module is for, which decides how freely it may be restyled.
enum ModuleRole {
  /// Carries data: may shrink and take any dot shape.
  data,

  /// Timing, format and version bits: always drawn close to full size.
  structural,

  /// Inside a finder or alignment marker: drawn as one solid shape, not as dots.
  marker,
}

typedef ModulePosition = ({int row, int col});

/// A QR code as a square of dark and light modules, with the job of each one worked out.
class QrMatrix {
  /// [dark] holds one value per module, row by row: 1 for dark, 0 for light.
  factory QrMatrix({required int version, required Uint8List dark}) {
    final size = sizeOf(version);
    assert(dark.length == size * size, 'A version $version code has $size modules a side.');
    final finders = [(row: 0, col: 0), (row: 0, col: size - 7), (row: size - 7, col: 0)];
    final alignments = _findAlignments(version);
    return QrMatrix._(
      size: size,
      version: version,
      dark: dark,
      roles: _assignRoles(size, version, finders, alignments),
      finders: finders,
      alignments: alignments,
    );
  }

  const QrMatrix._({
    required this.size,
    required this.version,
    required this._dark,
    required this._roles,
    required this.finders,
    required this.alignments,
  });

  static int sizeOf(int version) => version * 4 + 17;

  /// Modules along one side.
  final int size;
  final int version;
  final Uint8List _dark;
  final Uint8List _roles;

  /// Top-left module of each 7x7 finder.
  final List<ModulePosition> finders;

  /// Centre module of each 5x5 alignment marker.
  final List<ModulePosition> alignments;

  bool isDark(int row, int col) => _dark[row * size + col] == 1;

  ModuleRole roleAt(int row, int col) => ModuleRole.values[_roles[row * size + col]];
}

/// Row and column coordinates that alignment markers sit on, per the QR specification.
List<int> _alignmentCoordinates(int version) {
  if (version == 1) return const [];
  final size = QrMatrix.sizeOf(version);
  final count = version ~/ 7 + 2;
  final step = version == 32 ? 26 : ((size - 13) / (count * 2 - 2)).ceil() * 2;
  return [6, for (var i = count - 2; i >= 0; i--) size - 7 - i * step];
}

List<ModulePosition> _findAlignments(int version) {
  final last = QrMatrix.sizeOf(version) - 7;
  final coordinates = _alignmentCoordinates(version);
  bool isFinder(int row, int col) =>
      (row == 6 && (col == 6 || col == last)) || (row == last && col == 6);
  return [
    for (final row in coordinates)
      for (final col in coordinates)
        if (!isFinder(row, col)) (row: row, col: col),
  ];
}

Uint8List _assignRoles(
  int size,
  int version,
  List<ModulePosition> finders,
  List<ModulePosition> alignments,
) {
  final roles = Uint8List(size * size);
  void mark(int top, int left, int height, int width, ModuleRole role) {
    for (var row = max(0, top); row < min(size, top + height); row++) {
      for (var col = max(0, left); col < min(size, left + width); col++) {
        final index = row * size + col;
        roles[index] = max(roles[index], role.index);
      }
    }
  }

  // Timing lines, then format bits beside the finders, then version bits.
  const structural = ModuleRole.structural;
  mark(6, 0, 1, size, structural);
  mark(0, 6, size, 1, structural);
  mark(8, 0, 1, 9, structural);
  mark(0, 8, 9, 1, structural);
  mark(8, size - 8, 1, 8, structural);
  mark(size - 8, 8, 8, 1, structural);
  if (version >= 7) {
    mark(0, size - 11, 6, 3, structural);
    mark(size - 11, 0, 3, 6, structural);
  }

  // Finders include their one-module light separator.
  for (final (:row, :col) in finders) {
    mark(row - 1, col - 1, 9, 9, ModuleRole.marker);
  }
  for (final (:row, :col) in alignments) {
    mark(row - 2, col - 2, 5, 5, ModuleRole.marker);
  }
  return roles;
}
