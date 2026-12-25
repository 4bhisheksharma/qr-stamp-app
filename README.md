# QR Stamp

Turn a link and a picture into a QR code stamp. The Flutter version of the QR Stamp website, for
Android and iOS.

## Run

```sh
flutter run
flutter test
```

Judge how smooth it is with `flutter run --release`. A debug build is always much slower.

## Structure

- `lib/core/`: theme, sounds, paper, layout and widgets that every feature shares
- `lib/features/<name>/`: one folder per feature, split into `domain`, `data` and `presentation`
- `lib/app/app.dart`: puts everything together

## Publish

See [assets/play_store/README.md](assets/play_store/README.md).
