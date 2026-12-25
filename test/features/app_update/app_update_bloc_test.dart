import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_stamp/features/app_update/domain/services/app_updater.dart';
import 'package:qr_stamp/features/app_update/presentation/bloc/app_update_bloc.dart';

import '../../helpers/fake_app_updater.dart';

void main() {
  late FakeAppUpdater store;
  setUp(() => store = FakeAppUpdater());
  AppUpdateBloc build() => AppUpdateBloc(updater: store);

  blocTest(
    'says nothing without a new version',
    build: build,
    act: (bloc) => bloc.add(const AppUpdateChecked()),
    expect: () => <AppUpdateState>[],
    verify: (_) => expect(store.calls, ['check']),
  );

  blocTest(
    'downloads a new version and then offers to install it',
    setUp: () => store.status = UpdateStatus.available,
    build: build,
    act: (bloc) async {
      bloc.add(const AppUpdateChecked());
      await bloc.stream.first;
      bloc.add(const AppUpdateInstallPressed());
    },
    expect: () => [AppUpdateState.ready, AppUpdateState.idle],
    verify: (_) => expect(store.calls, ['check', 'download', 'install']),
  );

  blocTest(
    'offers one that was downloaded earlier, and leaves it when told so',
    setUp: () => store.status = UpdateStatus.downloaded,
    build: build,
    act: (bloc) async {
      bloc.add(const AppUpdateChecked());
      await bloc.stream.first;
      bloc.add(const AppUpdateLaterPressed());
    },
    expect: () => [AppUpdateState.ready, AppUpdateState.idle],
    verify: (_) => expect(store.calls, ['check']),
  );

  blocTest(
    'takes no for an answer',
    setUp: () => store
      ..status = UpdateStatus.available
      ..agrees = false,
    build: build,
    act: (bloc) => bloc.add(const AppUpdateChecked()),
    expect: () => <AppUpdateState>[],
  );

  blocTest(
    'stays quiet when the store does not answer',
    setUp: () => store.error = StateError('offline'),
    build: build,
    act: (bloc) => bloc.add(const AppUpdateChecked()),
    expect: () => <AppUpdateState>[],
    errors: () => [isStateError],
  );
}
