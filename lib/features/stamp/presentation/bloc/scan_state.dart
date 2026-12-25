part of 'scan_bloc.dart';

/// What the label under the stamp says.
enum ScanStatus {
  checking('Checking'),
  good('Scans well'),
  weak('May not scan', advice: 'Increase dot size or scan safety'),
  lost('Will not scan', advice: 'Increase dot size and scan safety'),
  noLink('Add a link to start'),
  linkTooLong('Too much text', advice: 'Shorten the link');

  const ScanStatus(this.title, {this.advice});

  final String title;
  final String? advice;
}

final class ScanState extends Equatable {
  const ScanState(this.status);

  final ScanStatus status;

  @override
  List<Object?> get props => [status];
}
