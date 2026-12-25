import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_stamp/app/app.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_artwork.dart';
import 'package:qr_stamp/features/stamp/presentation/bloc/artwork_bloc.dart';
import 'package:qr_stamp/features/stamp/presentation/bloc/scan_bloc.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_settings.dart';
import 'package:qr_stamp/features/studio/presentation/bloc/studio_bloc.dart';
import 'package:qr_stamp/features/studio/presentation/pages/studio_page.dart';

import 'mocks.dart';

/// The whole app in a window of a chosen size, with a silent sound player.
class Editor {
  Editor(this.tester);

  final WidgetTester tester;
  final player = MockSoundPlayer();

  T _bloc<T extends StateStreamableSource<Object?>>() =>
      tester.element(find.byType(StudioPage)).read<T>();

  StudioBloc get studio => _bloc();
  StampSettings get settings => studio.state.settings;
  StampResult? get result => _bloc<ArtworkBloc>().state.result;

  Future<void> open(Size window) async {
    tester.view.devicePixelRatio = 1;
    resize(window);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(QrStampApp(soundPlayer: player));
    await waitForScan();
  }

  void resize(Size window) => tester.view.physicalSize = window;

  Future<void> tap(Finder target) async {
    await tester.tap(target);
    await settle();
  }

  /// Lets short animations finish. The stamp itself is not redrawn yet.
  Future<void> settle() async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
  }

  /// Drawing and testing a stamp takes real time, which widget tests otherwise hold still.
  Future<void> waitForScan() async {
    for (var i = 0; i < 150; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 50));
      if (_bloc<ScanBloc>().state.status != ScanStatus.checking) return settle();
    }
    fail('The stamp was never tested.');
  }
}

/// The control that screen readers know by this name.
Finder control(String label) => find.bySemanticsLabel(label);
