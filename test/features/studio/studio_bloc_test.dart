import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_fields.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_options.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_picture.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_settings.dart';
import 'package:qr_stamp/features/studio/domain/entities/studio_section.dart';
import 'package:qr_stamp/features/studio/domain/usecases/shuffle_look.dart';
import 'package:qr_stamp/features/studio/presentation/bloc/studio_bloc.dart';

void main() {
  const defaults = StampSettings.defaults;
  late StudioBloc bloc;
  setUp(() => bloc = StudioBloc(shuffleLook: ShuffleLook(Random(1))));
  tearDown(() => bloc.close());

  Future<StampSettings> after(List<StudioEvent> events) async {
    events.forEach(bloc.add);
    await pumpEventQueue();
    return bloc.state.settings;
  }

  test('treats one drag as one undo step', () async {
    final zoomed = await after(const [
      StudioNumberAdjusted(NumberField.zoom, 1.2),
      StudioNumberAdjusted(NumberField.zoom, 2),
      StudioEditSettled(),
      StudioNumberAdjusted(NumberField.zoom, 3),
      StudioUndone(),
    ]);
    expect(zoomed.zoom, 2);
    expect(await after(const [StudioUndone()]), defaults);
    expect((await after(const [StudioRedone()])).zoom, 2);
  });

  test('typing and typing it back leaves nothing to undo', () async {
    await after([
      const StudioWordsEdited(WordField.caption, 'X'),
      StudioWordsEdited(WordField.caption, defaults.caption),
      const StudioEditSettled(),
    ]);
    expect(bloc.state.canUndo, isFalse);
  });

  test('resets one section as a single undo step', () async {
    final spark = defaults.copyWith(shape: DotShape.spark, paper: PaperColor.ice);
    final reset = await after([
      StudioSettingsChanged(spark),
      const StudioSectionReset(StudioSection.dots),
    ]);
    expect(reset, defaults.copyWith(paper: PaperColor.ice));
    expect(await after(const [StudioUndone()]), spark);
  });

  test('keeps the link when starting over', () async {
    final mine = defaults.copyWith(link: 'mine', shape: DotShape.spark);
    expect(
      await after([StudioSettingsChanged(mine), const StudioRestarted()]),
      defaults.copyWith(link: 'mine'),
    );
  });

  test('shuffling changes the whole look but not the link or the tone', () async {
    for (var press = 0; press < 50; press++) {
      final before = bloc.state.settings;
      final now = await after(const [StudioShuffled()]);
      expect(now.picture, isNot(before.picture));
      expect(now.shape, isNot(before.shape));
      expect(now.ink, isNot(before.ink));
      expect(now.paper, isNot(before.paper));
      expect(now.caption, isNot(before.caption));
      expect(now.frame, isNot(FrameStyle.bare));
      expect((now.link, now.dotSize, now.contrast), (before.link, before.dotSize, before.contrast));
    }
  });

  test('shuffling leaves your own picture and caption alone', () async {
    for (final caption in ['My own words', '']) {
      final mine = defaults.copyWith(picture: const OwnStampPicture('1'), caption: caption);
      final now = await after([StudioSettingsChanged(mine), const StudioShuffled()]);
      expect((now.picture, now.caption), (mine.picture, caption));
    }
  });

  group('own pictures', () {
    const one = OwnStampPicture('one');
    const two = OwnStampPicture('two');

    test('a new one starts out centred, and undo goes back to the earlier one', () async {
      final added = await after(const [
        StudioPictureAdded('one'),
        StudioNumberAdjusted(NumberField.zoom, 2),
        StudioNumberAdjusted(NumberField.panX, 0.5),
        StudioPictureAdded('two'),
      ]);
      expect(added, defaults.copyWith(picture: two));
      final undone = await after(const [StudioUndone()]);
      expect(undone, defaults.copyWith(picture: one, zoom: 2, panX: 0.5));
    });

    test('no step is left pointing at a removed one', () async {
      await after(const [StudioPictureAdded('one'), StudioPictureAdded('two')]);
      expect(
        (await after(const [
          StudioPicturesKept({'two'}),
        ])).picture,
        two,
      );
      expect(await after(const [StudioUndone()]), defaults);
      expect(bloc.state.canUndo, isFalse);
      await after(const [StudioRedone(), StudioPicturesKept({})]);
      expect(bloc.state.settings, defaults);
      expect((bloc.state.canUndo, bloc.state.canRedo), (false, false));
    });

    test('Shuffle never swaps one out', () async {
      final shuffled = await after(const [StudioPictureAdded('one'), StudioShuffled()]);
      expect(shuffled.picture, one);
    });
  });
}
