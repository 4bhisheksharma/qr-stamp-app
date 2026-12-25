import 'package:equatable/equatable.dart';

/// How many ways of looking at a stamp could be read as the right text.
class ScanScore extends Equatable {
  const ScanScore({required this.readable, required this.total});

  final int readable;
  final int total;

  @override
  List<Object?> get props => [readable, total];
}
