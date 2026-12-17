# Family Compass for Flutter

[Try the web demo](https://abdullahshamadeh.github.io/SMAC2026/) · [Project overview](../../README.md) · [Source](lib/) · [Widget tests](test/)

The four views are Today, Chat, Compass and Together. Switch tabs without losing your draft. Tap the app name to start a new story. The browser guide appears on wide screens and the app fills the available space on smaller displays.

<p>
  <img src="../../docs/assets/shared.png" width="245" alt="Shared arrival information with a source and time">
  <img src="../../docs/assets/arabic.png" width="245" alt="Arabic Today screen in dark mode with right-to-left navigation">
</p>

The demo uses a simulated family and local fixtures. Arabic navigation, the guide, and key Today-screen text use right-to-left layout. Some scripted content remains in English.

## Run locally

Use Flutter 3.44.8 in this directory.

```sh
flutter pub get --enforce-lockfile
flutter analyze
flutter test
flutter run -d chrome
```

## Browser release

```sh
flutter build web --release --no-web-resources-cdn --base-href /SMAC2026/
```

The published files come from `build/web/` on the `gh-pages` branch. The base path includes both slashes. CanvasKit, DM Sans and Noto Sans Arabic ship with the demo. The two font licenses are in [assets/fonts](assets/fonts/). The HTML loading screen links to a written walkthrough for browsers that cannot load Flutter.

## Refresh the screenshots

```sh
flutter test tool/generate_previews.dart
```

The renderer loads the app fonts and uses the same Flutter widgets and sample events as the interactive demo. It writes five PNGs to [docs/assets](../../docs/assets/). The older prototype images are preserved for comparison.
