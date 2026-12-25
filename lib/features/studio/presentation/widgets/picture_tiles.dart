import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/core/layout/window_layout.dart';
import 'package:qr_stamp/core/layout/window_scope.dart';
import 'package:qr_stamp/core/theme/app_text_styles.dart';
import 'package:qr_stamp/core/widgets/picture_tile.dart';
import 'package:qr_stamp/core/widgets/removable.dart';
import 'package:qr_stamp/core/widgets/upload_tile.dart';
import 'package:qr_stamp/features/pictures/presentation/bloc/pictures_bloc.dart';
import 'package:qr_stamp/features/stamp/domain/repositories/picture_repository.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_options.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_picture.dart';
import 'package:qr_stamp/features/studio/presentation/bloc/studio_bloc.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/section_panel.dart';

/// Every picture to choose from: a tile to add one, the person's own, newest first, then ours.
class PictureTiles extends StatelessWidget {
  const PictureTiles({super.key});

  /// Past this many tiles, they get smaller and use two rows.
  static const _tilesPerRow = 5;

  /// The narrowest a tile may get on a phone on its side, where a second row is best avoided.
  static const double _narrowest = 28;

  @override
  Widget build(BuildContext context) {
    final own = context.select((PicturesBloc bloc) => bloc.state.pictures);
    final WindowScope(:layout, :metrics, :window) = WindowScope.of(context);
    final count = 1 + own.length + SamplePicture.values.length;
    final isCrowded = count > _tilesPerRow;
    final isShort = window.height <= 780;
    final isSideways = layout == WindowLayout.sideways;
    final gap = isCrowded && isShort ? 7.0 : 8.0;
    final height = isCrowded ? (isShort ? 32.0 : 36.0) : metrics.tile;

    final tiles = [
      UploadTile(
        key: const ValueKey('upload'),
        text: own.isEmpty ? 'Upload' : 'New',
        label: 'Upload a picture',
        height: height,
        onPressed: () => context.read<PicturesBloc>().add(const PictureUploadPressed()),
      ),
      for (final (index, picture) in own.indexed.toList().reversed)
        _OwnTile(
          key: ValueKey(picture.id),
          id: picture.id,
          image: picture.image,
          label: 'Your picture ${index + 1}',
          height: height,
          overhang: isSideways ? 2 : 6,
        ),
      for (final sample in SamplePicture.values)
        _SampleTile(key: ValueKey(sample), sample: sample, height: height),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: metrics.gap,
      children: [
        Semantics(
          container: true,
          explicitChildNodes: true,
          label: 'Picture',
          child: LayoutBuilder(
            builder: (context, space) {
              final fitting = (space.maxWidth + gap) ~/ (_narrowest + gap);
              final columns = !isCrowded
                  ? count
                  : isSideways
                  ? min(count, fitting)
                  : _tilesPerRow;
              // A hair less than its share, so that rounding never pushes one to the next row.
              final width = (space.maxWidth - gap * (columns - 1)) / columns - 0.01;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                clipBehavior: Clip.none,
                children: [
                  for (final tile in tiles) SizedBox(key: tile.key, width: width, child: tile),
                ],
              );
            },
          ),
        ),
        if (layout == WindowLayout.wide && !(isCrowded && isShort))
          Text('Your pictures are saved only in this app.', style: AppTextStyles.label),
      ],
    );
  }
}

class _OwnTile extends StatelessWidget {
  const _OwnTile({
    required this.id,
    required this.image,
    required this.label,
    required this.height,
    required this.overhang,
    super.key,
  });

  final String id;
  final ui.Image image;
  final String label;
  final double height;
  final double overhang;

  @override
  Widget build(BuildContext context) {
    final picture = OwnStampPicture(id);
    final isChosen = context.select((StudioBloc bloc) => bloc.state.settings.picture == picture);
    return Removable(
      label: 'Remove ${label.toLowerCase()}',
      isInUse: isChosen,
      overhang: overhang,
      onRemove: () => context.read<PicturesBloc>().add(PictureRemoved(id)),
      child: PictureTile(
        label: label,
        picture: image,
        isChosen: isChosen,
        height: height,
        onPressed: () => context.changeStamp((stamp) => stamp.copyWith(picture: picture)),
      ),
    );
  }
}

class _SampleTile extends StatefulWidget {
  const _SampleTile({required this.sample, required this.height, super.key});

  final SamplePicture sample;
  final double height;

  @override
  State<_SampleTile> createState() => _SampleTileState();
}

class _SampleTileState extends State<_SampleTile> {
  late final _picture = SampleStampPicture(widget.sample);
  late final Future<ui.Image> _image = context.read<PictureRepository>().load(_picture);

  @override
  Widget build(BuildContext context) {
    final isChosen = context.select((StudioBloc bloc) => bloc.state.settings.picture == _picture);
    return FutureBuilder(
      future: _image,
      builder: (context, loading) => PictureTile(
        label: widget.sample.label,
        picture: loading.data,
        isChosen: isChosen,
        height: widget.height,
        onPressed: () => context.changeStamp((stamp) => stamp.copyWith(picture: _picture)),
      ),
    );
  }
}
