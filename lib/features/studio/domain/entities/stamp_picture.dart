import 'package:equatable/equatable.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_options.dart';

/// Which picture is behind the dots.
sealed class StampPicture extends Equatable {
  const StampPicture();
}

final class SampleStampPicture extends StampPicture {
  const SampleStampPicture(this.sample);

  final SamplePicture sample;

  @override
  List<Object?> get props => [sample];
}

/// One of the person's own pictures, known by its id.
final class OwnStampPicture extends StampPicture {
  const OwnStampPicture(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}
