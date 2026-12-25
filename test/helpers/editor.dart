import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_stamp/app/app.dart';
import 'package:qr_stamp/features/notice/presentation/bloc/notice_bloc.dart';
import 'package:qr_stamp/features/pictures/data/file_own_picture_repository.dart';
import 'package:qr_stamp/features/pictures/presentation/bloc/pictures_bloc.dart';
import 'package:qr_stamp/features/print/presentation/bloc/printer_bloc.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_artwork.dart';
import 'package:qr_stamp/features/stamp/presentation/bloc/artwork_bloc.dart';
import 'package:qr_stamp/features/stamp/presentation/bloc/scan_bloc.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_settings.dart';
import 'package:qr_stamp/features/studio/presentation/bloc/studio_bloc.dart';
import 'package:qr_stamp/features/studio/presentation/pages/studio_page.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/section_tabs.dart';

import 'fake_app_updater.dart';
import 'fake_file_delivery.dart';
import 'fake_picture_chooser.dart';
import 'mocks.dart';

/// The whole app in a window of a chosen size, with a silent sound player and a folder of its own.
class Editor {
  Editor(this.tester);

  final WidgetTester tester;
  final player = MockSoundPlayer();
  final chooser = FakePictureChooser();
  final delivery = FakeFileDelivery();
  final updater = FakeAppUpdater();
  final folder = Directory.systemTemp.createTempSync('qr_stamp_test');

  T _bloc<T extends StateStreamableSource<Object?>>() =>
      tester.element(find.byType(StudioPage)).read<T>();

  StudioBloc get studio => _bloc();
  PicturesBloc get pictures => _bloc();
  PrinterBloc get printer => _bloc();
  StampSettings get settings => studio.state.settings;
  StampResult? get result => _bloc<ArtworkBloc>().state.result;

  Future<void> open(Size window) async {
    tester.view.devicePixelRatio = 1;
    resize(window);
    addTearDown(tester.view.reset);
    addTearDown(() => folder.deleteSync(recursive: true));
    await tester.pumpWidget(
      QrStampApp(
        soundPlayer: player,
        pictureChooser: chooser,
        ownPictures: FileOwnPictureRepository(openFolder: () async => folder),
        fileDelivery: delivery,
        appUpdater: updater,
      ),
    );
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
  Future<void> waitForScan() =>
      waitUntil('the stamp is tested', () => _bloc<ScanBloc>().state.status != ScanStatus.checking);

  /// Waits for a short message, and then for it to go away and the stamp to be ready.
  Future<void> waitForNotice(String message) async {
    await waitUntil('it says "$message"', () => find.text(message).evaluate().isNotEmpty);
    await tester.pump(NoticeBloc.visibleFor);
    await settle();
    expect(find.text(message), findsNothing);
    await waitForScan();
  }

  Future<void> openTab(String name) =>
      tap(find.descendant(of: find.byType(SectionTabs), matching: find.text(name)));

  /// Pulls the lever, or agrees to a sheet, and waits for the paper to be out.
  Future<void> print(Finder start) async {
    await tap(start);
    await waitUntil('it is printed', () => printer.state is! PrinterRunning);
  }

  Future<void> waitUntil(String what, bool Function() isDone) async {
    for (var i = 0; i < 150; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 50));
      if (isDone()) return settle();
    }
    fail('Waited in vain until $what.');
  }
}

/// The control that screen readers know by this name.
Finder control(String label) => find.bySemanticsLabel(label);
